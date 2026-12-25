defmodule TwitchService.Chat.Store do
  @moduledoc "Persistence and queries for recorded chat messages."
  import Ecto.Query

  alias TwitchTools.Repo
  alias TwitchService.Chat.Message

  @doc """
  Records a normalized message from `TwitchService.Chat.Broker` (it carries the
  raw event under `:raw`). Safe to call twice: duplicates are ignored.
  """
  def record(%{raw: event}), do: record_event(event)

def record_event(event) do
  result =
    event
    |> Message.from_event()
    |> Repo.insert(on_conflict: :nothing, conflict_target: :twitch_message_id)

  case result do
    # a duplicate (ignored by on_conflict) comes back with id nil: don't rebroadcast it
    {:ok, %Message{id: id} = message} when not is_nil(id) ->
      TwitchService.Chat.Live.broadcast(message)
    _ ->
      :ok
  end

  result
end

  @doc """
  Latest messages, oldest first (ready to render top to bottom).

  Options:
    * `:limit`      - default 50
    * `:chatter_id` - only this user
    * `:type`       - a message_type, e.g. "text"
    * `:before_id`  - messages with id lower than this (pagination)
    * `:after_id`   - messages with id higher than this (polling for new ones)
    * `:since`      - a DateTime
  """
  def list_recent(opts \\ []) do
    n = Keyword.get(opts, :limit, 50)

    Message
    |> filter(opts)
    |> order_by([m], desc: m.id)
    |> limit(^n)
    |> Repo.all()
    |> Enum.reverse()
  end

  def prune_older_than(days) when is_integer(days) and days > 0 do
    cutoff = DateTime.add(DateTime.utc_now(), -days * 86_400, :second)
    {count, _} = Repo.delete_all(from m in Message, where: m.received_at < ^cutoff)
    count
  end

  defp filter(query, opts), do: Enum.reduce(opts, query, &apply_filter/2)

  defp apply_filter({:chatter_id, id}, q), do: where(q, [m], m.chatter_id == ^id)
  defp apply_filter({:type, type}, q), do: where(q, [m], m.message_type == ^type)
  defp apply_filter({:before_id, id}, q), do: where(q, [m], m.id < ^id)
  defp apply_filter({:after_id, id}, q), do: where(q, [m], m.id > ^id)
  defp apply_filter({:since, dt}, q), do: where(q, [m], m.received_at >= ^dt)
  defp apply_filter(_other, q), do: q
end
