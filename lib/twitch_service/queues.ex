defmodule TwitchService.Queues do
  @moduledoc """
  Queues for everything that happens during a stream.

      TwitchService.Queues.add("Main", "sound", %{"file" => "raid.mp3", "output" => "stream"})
      TwitchService.Queues.add("Main", "timer", %{"seconds" => 5, "label" => "Test"})

  Items wait their turn, then run as their own GenServer (see
  `TwitchService.Queues.Item`). Within a queue they go first in, first out. The
  dashboard (`/dashboard/queues`) sets priorities and the rules between queues
  (see `TwitchService.Queues.Link`). Nothing running is ever interrupted by
  another item.
  """
  import Ecto.Query

  alias TwitchService.Queues.{Entry, Items, Link, Queue, Rules, Scheduler}
  alias TwitchTools.Repo

  @default_types %{
    "timer" => Items.Timer,
    "sound" => Items.Sound,
    "action" => TwitchService.Plugins.ActionItem
  }

  @doc "The known item types, `name => module`."
  def types, do: Map.merge(@default_types, Application.get_env(:twitch_tools, :queue_items, %{}))

  def fetch_type(type) do
    case Map.fetch(types(), type) do
      {:ok, module} -> {:ok, module}
      :error -> {:error, :unknown_type}
    end
  end

  def title(%Entry{} = entry) do
    case fetch_type(entry.type) do
      {:ok, module} -> module.title(entry.payload, entry.count)
      _ -> "#{entry.type} (unknown type)"
    end
  end

  @doc "Adds to a queue, given by name, id or struct. Similar waiting items are grouped."
  def add(queue, type, payload \\ %{}), do: call({:add, queue, type, payload})

  @doc "`rules` is `%{exclusive: [ids], holds: [ids]}`."
  def create_queue(attrs, rules \\ %{}), do: call({:save_queue, nil, attrs, rules})
  def update_queue(id, attrs, rules \\ nil), do: call({:save_queue, id, attrs, rules})
  @doc "Deletes a queue with its items, stopping the running ones."
  def delete_queue(id), do: call({:delete_queue, id})

  @doc "A paused queue starts nothing new; what is running finishes."
  def pause(id), do: call({:pause, id, true})
  def resume(id), do: call({:pause, id, false})
  def pause_all, do: call({:pause_all, true})
  def resume_all, do: call({:pause_all, false})

  @doc "Stops a running item, or removes a waiting one."
  def skip(entry_id), do: call({:skip, entry_id})
  @doc "Removes everything waiting in a queue."
  def clear(queue_id), do: call({:clear, queue_id})

  @doc "Queues a past item again."
  def replay(entry_id) do
    case Repo.get(Entry, entry_id) do
      nil -> {:error, :not_found}
      entry -> add(entry.queue_id, entry.type, entry.payload)
    end
  end

  def topic, do: "queues"
  def subscribe, do: Phoenix.PubSub.subscribe(TwitchTools.PubSub, topic())

  # stopping items can take a few seconds
  defp call(message), do: GenServer.call(Scheduler, message, 30_000)

  @doc "Everything the dashboard shows, queues in priority order."
  def snapshot do
    # asked first: it also waits for the recovery done when the scheduler starts
    paused_all = GenServer.call(Scheduler, :paused_all?, 30_000)

    queues = Repo.all(from(q in Queue, order_by: [desc: q.priority, asc: q.id]))
    links = Repo.all(Link)

    active =
      Repo.all(
        from(e in Entry,
          where: e.status in ["running", "waiting"],
          order_by: [asc: e.queued_at, asc: e.id]
        )
      )

    running = count(active, "running")
    waiting = count(active, "waiting")
    stats = stats()

    views =
      Enum.map(queues, fn queue ->
        mine = Enum.filter(active, &(&1.queue_id == queue.id))

        %{
          queue: queue,
          running: Enum.filter(mine, &(&1.status == "running")),
          waiting: Enum.filter(mine, &(&1.status == "waiting")),
          history: history(queue.id),
          wait: Map.get(stats, queue.id),
          held_by: Rules.blocked_by(queue, links, running, waiting, queues),
          busy: Rules.busy_partners(queue, links, running),
          exclusive:
            for %{kind: "exclusive"} = l <- links, queue.id in [l.queue_id, l.other_id] do
              if l.queue_id == queue.id, do: l.other_id, else: l.queue_id
            end,
          holds: for(%{kind: "holds"} = l <- links, l.queue_id == queue.id, do: l.other_id)
        }
      end)

    %{queues: views, paused_all: paused_all}
  end

  defp count(entries, status) do
    entries |> Enum.filter(&(&1.status == status)) |> Enum.frequencies_by(& &1.queue_id)
  end

  defp history(queue_id) do
    Repo.all(
      from(e in Entry,
        where: e.queue_id == ^queue_id and e.status not in ["running", "waiting"],
        order_by: [desc: e.finished_at, desc: e.id],
        limit: 5
      )
    )
  end

  # average and longest wait, in seconds, of what started in the last 24 hours
  defp stats do
    since = DateTime.add(DateTime.utc_now(), -1, :day)

    from(e in Entry, where: e.started_at > ^since, select: {e.queue_id, e.queued_at, e.started_at})
    |> Repo.all()
    |> Enum.group_by(&elem(&1, 0), fn {_, queued, started} ->
      DateTime.diff(started, queued, :millisecond) / 1000
    end)
    |> Map.new(fn {id, waits} ->
      {id, %{average: Enum.sum(waits) / length(waits), longest: Enum.max(waits)}}
    end)
  end
end
