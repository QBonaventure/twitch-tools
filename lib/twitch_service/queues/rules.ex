defmodule TwitchService.Queues.Rules do
  @moduledoc """
  Decides which queue may start its next item. Pure functions, no process and
  no database.

  `links` is a list of `%{kind: ..., queue_id: ..., other_id: ...}`, `running`
  and `waiting` map a queue id to a number of items.
  """

  @doc """
  The queue that should start an item now, or nil. `oldest` maps a queue id to
  when its next item was queued, to share fairly between equal priorities.
  """
  def next(queues, links, running, waiting, oldest) do
    queues
    |> Enum.sort_by(&{-&1.priority, Map.get(oldest, &1.id), &1.id})
    |> pick(links, running, waiting, MapSet.new())
  end

  defp pick([], _links, _running, _waiting, _reserved), do: nil

  defp pick([queue | rest], links, running, waiting, reserved) do
    cond do
      blocked_by(queue, links, running, waiting, [queue | rest]) != [] ->
        pick(rest, links, running, waiting, reserved)

      not ready?(queue, running, waiting) or MapSet.member?(reserved, queue.id) ->
        pick(rest, links, running, waiting, reserved)

      busy_partners(queue, links, running) != [] ->
        # It goes next: lower priority partners must not slip in before it,
        # or a busy queue could keep it waiting forever.
        reserved = Enum.reduce(partners(queue.id, links), reserved, &MapSet.put(&2, &1))
        pick(rest, links, running, waiting, reserved)

      true ->
        queue
    end
  end

  defp ready?(queue, running, waiting) do
    not queue.paused and Map.get(waiting, queue.id, 0) > 0 and
      Map.get(running, queue.id, 0) < queue.max_at_once
  end

  @doc """
  Ids of the queues holding this one back. A paused queue only holds others
  while something of it is still running.
  """
  def blocked_by(queue, links, running, waiting, queues) do
    paused = for q <- queues, q.paused, into: MapSet.new(), do: q.id

    for %{kind: "holds", queue_id: holder, other_id: id} <- links,
        id == queue.id,
        Map.get(running, holder, 0) > 0 or
          (Map.get(waiting, holder, 0) > 0 and not MapSet.member?(paused, holder)),
        do: holder
  end

  @doc "Ids of the queues it cannot overlap with which are running something."
  def busy_partners(queue, links, running) do
    Enum.filter(partners(queue.id, links), &(Map.get(running, &1, 0) > 0))
  end

  defp partners(id, links) do
    for %{kind: "exclusive", queue_id: a, other_id: b} <- links, id in [a, b] do
      if a == id, do: b, else: a
    end
    |> Enum.uniq()
  end

  @doc "True if the \"holds\" links go in a circle, which would freeze those queues."
  def cycle?(links) do
    graph =
      for %{kind: "holds", queue_id: a, other_id: b} <- links, reduce: %{} do
        acc -> Map.update(acc, a, [b], &[b | &1])
      end

    Enum.any?(Map.keys(graph), &reaches?(graph, Map.get(graph, &1, []), &1, MapSet.new()))
  end

  defp reaches?(_graph, [], _target, _seen), do: false
  defp reaches?(_graph, [target | _], target, _seen), do: true

  defp reaches?(graph, [node | rest], target, seen) do
    if MapSet.member?(seen, node) do
      reaches?(graph, rest, target, seen)
    else
      reaches?(graph, Map.get(graph, node, []) ++ rest, target, MapSet.put(seen, node))
    end
  end
end
