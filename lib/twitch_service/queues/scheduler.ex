defmodule TwitchService.Queues.Scheduler do
  @moduledoc """
  The one process that changes queues and items, so that the rules between
  queues always see a consistent picture. Use `TwitchService.Queues`.
  """
  use GenServer
  import Ecto.Query
  require Logger

  alias TwitchService.Queues
  alias TwitchService.Queues.{Entry, ItemSupervisor, Link, Queue, Rules}
  alias TwitchTools.Repo

  @tick 1_000
  @history_days 7

  def start_link(opts), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @impl true
  def init(_opts) do
    # running: monitor ref => %{entry_id, queue_id, pid, timer}
    {:ok, %{running: %{}, paused_all: false}, {:continue, :recover}}
  end

  # After a restart: what was running is lost, what was waiting must not all
  # fire at once.
  @impl true
  def handle_continue(:recover, state) do
    now = DateTime.utc_now()

    Repo.update_all(where(Entry, status: "running"),
      set: [status: "failed", error: "interrupted by a restart", finished_at: now]
    )

    waiting = from(e in Entry, where: e.status == "waiting", select: e.queue_id)
    Repo.update_all(from(q in Queue, where: q.id in subquery(waiting)), set: [paused: true])

    cutoff = DateTime.add(now, -@history_days, :day)
    Repo.delete_all(from(e in Entry, where: e.finished_at < ^cutoff))

    Process.send_after(self(), :tick, @tick)
    {:noreply, state}
  end

  @impl true
  def handle_call(:paused_all?, _from, state), do: {:reply, state.paused_all, state}

  def handle_call({:add, queue, type, payload}, _from, state) do
    case add(queue, type, payload) do
      {:ok, entry} -> reply({:ok, entry}, state)
      error -> {:reply, error, state}
    end
  end

  def handle_call({:save_queue, id, attrs, rules}, _from, state) do
    case save_queue(id, attrs, rules) do
      {:ok, queue} -> reply({:ok, queue}, state)
      error -> {:reply, error, state}
    end
  end

  def handle_call({:delete_queue, id}, _from, state) do
    state = stop_where(state, &(&1.queue_id == id), "skipped")
    Repo.delete_all(where(Queue, id: ^id))
    reply(:ok, state)
  end

  def handle_call({:pause, id, paused?}, _from, state) do
    Repo.update_all(where(Queue, id: ^id), set: [paused: paused?])
    reply(:ok, state)
  end

  def handle_call({:pause_all, paused?}, _from, state) do
    reply(:ok, %{state | paused_all: paused?})
  end

  def handle_call({:skip, entry_id}, _from, state) do
    state = stop_where(state, &(&1.entry_id == entry_id), "skipped")

    Repo.update_all(where(Entry, id: ^entry_id, status: "waiting"),
      set: [status: "skipped", finished_at: DateTime.utc_now()]
    )

    reply(:ok, state)
  end

  def handle_call({:clear, queue_id}, _from, state) do
    Repo.update_all(where(Entry, queue_id: ^queue_id, status: "waiting"),
      set: [status: "skipped", finished_at: DateTime.utc_now()]
    )

    reply(:ok, state)
  end

  @impl true
  def handle_info(:tick, state) do
    Process.send_after(self(), :tick, @tick)

    case expire() do
      0 -> {:noreply, state}
      _ -> {:noreply, changed(dispatch(state))}
    end
  end

  def handle_info({:DOWN, ref, :process, _pid, reason}, state) do
    case Map.pop(state.running, ref) do
      {nil, _} ->
        {:noreply, state}

      {item, running} ->
        cancel_timer(item)
        {status, error} = outcome(reason)
        finish(item.entry_id, status, error)
        {:noreply, changed(dispatch(%{state | running: running}))}
    end
  end

  def handle_info({:time_limit, entry_id}, state) do
    state = stop_where(state, &(&1.entry_id == entry_id), "failed", "time limit reached")
    {:noreply, changed(dispatch(state))}
  end

  defp reply(result, state), do: {:reply, result, changed(dispatch(state))}

  defp changed(state) do
    Phoenix.PubSub.broadcast(TwitchTools.PubSub, Queues.topic(), :queues_changed)
    state
  end

  defp outcome(reason) when reason in [:normal, :shutdown], do: {"done", nil}
  defp outcome({:shutdown, {:failed, message}}), do: {"failed", to_string(message)}
  defp outcome(reason), do: {"failed", String.slice(Exception.format_exit(reason), 0, 500)}

  defp finish(entry_id, status, error) do
    Repo.update_all(where(Entry, id: ^entry_id),
      set: [status: status, error: error, finished_at: DateTime.utc_now()]
    )
  end

  defp stop_where(state, match?, status, error \\ nil) do
    {stopped, running} = Enum.split_with(state.running, fn {_ref, item} -> match?.(item) end)

    for {ref, item} <- stopped do
      Process.demonitor(ref, [:flush])
      cancel_timer(item)
      DynamicSupervisor.terminate_child(ItemSupervisor, item.pid)
      finish(item.entry_id, status, error)
    end

    %{state | running: Map.new(running)}
  end

  defp cancel_timer(%{timer: nil}), do: :ok
  defp cancel_timer(%{timer: timer}), do: Process.cancel_timer(timer)

  defp add(queue, type, payload) do
    with %Queue{} = queue <- find_queue(queue) || {:error, :unknown_queue},
         {:ok, module} <- Queues.fetch_type(type),
         :ok <- module.validate(payload) do
      key = module.group_key(payload)

      case queue.group_items && key && groupable(queue.id, type, key) do
        %Entry{} = entry ->
          entry
          |> Ecto.Changeset.change(
            count: entry.count + 1,
            payload: module.merge(entry.payload, payload)
          )
          |> Repo.update()

        _ ->
          Repo.insert(%Entry{
            queue_id: queue.id,
            type: type,
            payload: payload,
            group_key: key,
            queued_at: DateTime.utc_now()
          })
      end
    end
  end

  defp find_queue(%Queue{id: id}), do: Repo.get(Queue, id)
  defp find_queue(id) when is_integer(id), do: Repo.get(Queue, id)
  defp find_queue(name) when is_binary(name), do: Repo.get_by(Queue, name: name)

  defp groupable(queue_id, type, key) do
    Repo.one(
      from(e in Entry,
        where:
          e.queue_id == ^queue_id and e.type == ^type and e.group_key == ^key and
            e.status == "waiting",
        order_by: [desc: e.id],
        limit: 1
      )
    )
  end

  # rules: %{exclusive: [queue ids], holds: [queue ids]}, or nil to keep them
  defp save_queue(id, attrs, rules) do
    Repo.transaction(fn ->
      queue = if id, do: Repo.get!(Queue, id), else: %Queue{}

      queue =
        case queue |> Queue.changeset(attrs) |> Repo.insert_or_update() do
          {:ok, queue} -> queue
          {:error, changeset} -> Repo.rollback(changeset)
        end

      if rules, do: replace_rules(queue.id, rules)
      queue
    end)
  end

  defp replace_rules(id, rules) do
    # exclusivity works both ways: it may be stored on either side
    Repo.delete_all(
      from(l in Link,
        where: l.queue_id == ^id or (l.other_id == ^id and l.kind == "exclusive")
      )
    )

    rows =
      for {key, kind} <- [exclusive: "exclusive", holds: "holds"],
          other <- Enum.uniq(Map.get(rules, key, [])),
          other != id do
        %{queue_id: id, other_id: other, kind: kind}
      end

    Repo.insert_all(Link, rows)

    if Rules.cycle?(Repo.all(Link)), do: Repo.rollback(:circular_hold)
  end

  defp expire do
    now = DateTime.utc_now()

    from(q in Queue, where: not is_nil(q.max_wait))
    |> Repo.all()
    |> Enum.reduce(0, fn queue, total ->
      cutoff = DateTime.add(now, -queue.max_wait, :second)

      {count, _} =
        Repo.update_all(
          from(e in Entry,
            where: e.queue_id == ^queue.id and e.status == "waiting" and e.queued_at < ^cutoff
          ),
          set: [status: "expired", finished_at: now]
        )

      total + count
    end)
  end

  # Starts items one at a time, looking at the rules again after each.
  defp dispatch(%{paused_all: true} = state), do: state

  defp dispatch(state) do
    expire()

    waiting =
      from(e in Entry,
        where: e.status == "waiting",
        group_by: e.queue_id,
        select: {e.queue_id, count(e.id), min(e.queued_at)}
      )
      |> Repo.all()

    running = state.running |> Map.values() |> Enum.frequencies_by(& &1.queue_id)

    next =
      Rules.next(
        Repo.all(Queue),
        Repo.all(Link),
        running,
        Map.new(waiting, fn {id, count, _} -> {id, count} end),
        Map.new(waiting, fn {id, _, oldest} -> {id, DateTime.to_unix(oldest, :microsecond)} end)
      )

    case next do
      nil -> state
      queue -> dispatch(start_next(state, queue))
    end
  end

  defp start_next(state, queue) do
    entry =
      Repo.one!(
        from(e in Entry,
          where: e.queue_id == ^queue.id and e.status == "waiting",
          order_by: [asc: e.queued_at, asc: e.id],
          limit: 1
        )
      )

    entry =
      entry
      |> Ecto.Changeset.change(status: "running", started_at: DateTime.utc_now())
      |> Repo.update!()

    job = %{id: entry.id, payload: entry.payload, count: entry.count}

    with {:ok, module} <- Queues.fetch_type(entry.type),
         {:ok, pid} <- DynamicSupervisor.start_child(ItemSupervisor, {module, job}) do
      timer =
        queue.time_limit &&
          Process.send_after(self(), {:time_limit, entry.id}, queue.time_limit * 1000)

      item = %{entry_id: entry.id, queue_id: queue.id, pid: pid, timer: timer}
      put_in(state.running[Process.monitor(pid)], item)
    else
      error ->
        Logger.error("Could not start queue item #{entry.id}: #{inspect(error)}")
        finish(entry.id, "failed", "could not start: #{inspect(error)}")
        state
    end
  end
end
