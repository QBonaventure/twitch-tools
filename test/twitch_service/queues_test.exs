defmodule TwitchService.QueuesTest do
  # not async: the scheduler is one named process sharing the sandbox
  use TwitchTools.DataCase

  alias TwitchService.Queues
  alias TwitchService.Queues.{Entry, Queue, Rules}

  # An item that reports when it starts and waits to be told what to do.
  defmodule Manual do
    use TwitchService.Queues.Item

    @impl TwitchService.Queues.Item
    def title(payload, count), do: "#{payload["name"]} #{count}"

    @impl TwitchService.Queues.Item
    def group_key(payload), do: payload["group"]

    @impl true
    def init(job) do
      send(Process.whereis(:queue_test), {:started, job.payload["name"], self()})
      {:ok, job}
    end

    @impl true
    def handle_info(:finish, job), do: {:stop, :normal, job}
    def handle_info(:crash, _job), do: raise("boom")
  end

  setup do
    Process.register(self(), :queue_test)
    Application.put_env(:twitch_tools, :queue_items, %{"manual" => Manual})
    on_exit(fn -> Application.delete_env(:twitch_tools, :queue_items) end)
    Repo.delete_all(Queue)
    Enum.each(TwitchService.Queues.Supervisor.children(), &start_supervised!/1)
    Queues.subscribe()
    :ok
  end

  defp queue(name, attrs \\ %{}, rules \\ %{}) do
    {:ok, queue} = Queues.create_queue(Map.put(attrs, :name, name), rules)
    queue
  end

  defp add(queue, name, extra \\ %{}) do
    {:ok, entry} = Queues.add(queue.id, "manual", Map.put(extra, "name", name))
    entry
  end

  defp started(name) do
    assert_receive {:started, ^name, pid}, 1000
    pid
  end

  defp nothing_starts, do: refute_receive({:started, _, _}, 100)

  defp finish(pid), do: send(pid, :finish)

  defp await_status(entry, status, tries \\ 100) do
    case Repo.get!(Entry, entry.id) do
      %{status: ^status} = found -> found
      _ when tries > 0 -> Process.sleep(10) && await_status(entry, status, tries - 1)
      found -> flunk("still #{found.status}")
    end
  end

  test "one at a time, first in first out" do
    q = queue("a")
    first = add(q, "1")
    add(q, "2")

    pid = started("1")
    nothing_starts()
    finish(pid)
    started("2")
    await_status(first, "done")
  end

  test "exclusive queues never overlap, the higher priority goes next" do
    low = queue("low")
    high = queue("high", %{priority: 5}, %{exclusive: [low.id]})
    add(low, "l1")
    pid = started("l1")

    add(low, "l2")
    add(high, "h1")
    nothing_starts()

    finish(pid)
    pid = started("h1")
    nothing_starts()
    finish(pid)
    started("l2")
  end

  test "a holding queue blocks the other while it has anything" do
    low = queue("low")
    high = queue("high", %{}, %{holds: [low.id]})
    add(high, "h1")
    add(high, "h2")
    add(low, "l1")

    finish(started("h1"))
    pid = started("h2")
    nothing_starts()
    finish(pid)
    started("l1")
  end

  test "unrelated queues run side by side" do
    add(queue("a"), "a")
    add(queue("b"), "b")
    started("a")
    started("b")
  end

  test "circles of holds are refused" do
    a = queue("a")
    b = queue("b", %{}, %{holds: [a.id]})
    assert {:error, :circular_hold} = Queues.update_queue(a.id, %{}, %{holds: [b.id]})
  end

  test "pause, pause all and resume" do
    q = queue("a")
    Queues.pause(q.id)
    add(q, "1")
    nothing_starts()
    Queues.pause_all()
    Queues.resume(q.id)
    nothing_starts()
    Queues.resume_all()
    started("1")
  end

  test "skip, crash and time limit let the queue move on" do
    q = queue("a", %{time_limit: 1})
    skipped = add(q, "1")
    crashed = add(q, "2")
    slow = add(q, "3")
    add(q, "4")

    started("1")
    Queues.skip(skipped.id)
    await_status(skipped, "skipped")

    pid = started("2")

    ExUnit.CaptureLog.capture_log(fn ->
      send(pid, :crash)
      assert await_status(crashed, "failed").error =~ "boom"
    end)

    started("3")
    assert_receive {:started, "4", _}, 2000
    assert await_status(slow, "failed").error == "time limit reached"
  end

  test "groups waiting items of the same key, unless turned off" do
    q = queue("a")
    add(q, "playing", %{"group" => "follow"})
    started("playing")

    for n <- ~w(b c d), do: add(q, n, %{"group" => "follow"})
    assert [%{count: 3}] = Repo.all(where(Entry, status: "waiting"))

    Queues.update_queue(q.id, %{group_items: false})
    add(q, "e", %{"group" => "follow"})
    assert length(Repo.all(where(Entry, status: "waiting"))) == 2
  end

  test "items that waited too long expire" do
    q = queue("a", %{max_wait: 1})
    add(q, "1")
    started("1")
    late = add(q, "2")
    Process.sleep(1100)
    await_status(late, "expired", 200)
  end

  test "after a restart, waiting items stay, paused" do
    q = queue("a")
    running = add(q, "1")
    started("1")
    add(q, "2")

    stop_supervised!(TwitchService.Queues.Scheduler)
    start_supervised!(TwitchService.Queues.Scheduler)

    assert [%{queue: %{paused: true}, waiting: [_]}] = Queues.snapshot().queues
    assert Repo.get!(Entry, running.id).error =~ "restart"
  end

  test "rejects unknown queues, types and payloads" do
    q = queue("a")
    assert {:error, :unknown_queue} = Queues.add("nope", "manual")
    assert {:error, :unknown_type} = Queues.add(q.id, "nope")
    assert {:error, "seconds" <> _} = Queues.add("a", "timer", %{})
  end

  test "a lower priority queue cannot slip in front of one waiting for its turn" do
    queues =
      for {id, priority, max} <- [{1, 5, 1}, {2, 0, 2}],
          do: %{id: id, priority: priority, paused: false, max_at_once: max}

    links = [%{kind: "exclusive", queue_id: 1, other_id: 2}]
    assert Rules.next(queues, links, %{2 => 1}, %{1 => 1, 2 => 1}, %{}) == nil
  end
end
