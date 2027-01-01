defmodule TwitchService.Chat.Broker do
  use GenServer
  require Logger

  @max_seen 500

  def start_link(_opts), do: GenServer.start_link(__MODULE__, nil, name: __MODULE__)

  def publish(type, message_id, event) do
    GenServer.cast(__MODULE__, {:event, type, message_id, event})
  end

  @impl true
  def init(_), do: {:ok, %{seen: MapSet.new(), order: :queue.new()}}

  @impl true
  def handle_cast({:event, type, message_id, event}, state) do
    # Twitch can deliver the same notification twice: dedupe on message_id.
    if MapSet.member?(state.seen, message_id) do
      {:noreply, state}
    else
      state = remember(state, message_id)
      dispatch(type, event)
      {:noreply, state}
    end
  end

  defp dispatch("channel.chat.message", event) do
    msg = normalize(event)
    run_rules(TwitchService.Chat.Rules.all(), msg)
  end

  defp dispatch("channel.channel_points_custom_reward_redemption.add", event) do
    TwitchService.Events.record("channel.channel_points_custom_reward_redemption.add", event)
    TwitchService.Games.redeem(event)
  end

  defp dispatch("stream.online", _event), do: TwitchService.Games.Stream.set(true)
  defp dispatch("stream.offline", _event), do: TwitchService.Games.Stream.set(false)

  defp dispatch(type, event) do
    if TwitchService.Events.record(type, event) == :ignored,
      do: Logger.debug("Broker: no handler for #{type}")
  end

  defp run_rules([], _msg), do: :ok

  defp run_rules([rule | rest], msg) do
    matched? =
      try do
        rule.match.(msg)
      rescue
        e ->
          Logger.error("Rule #{rule.name} match crashed: #{Exception.message(e)}")
          false
      end

    if matched? do
      Task.Supervisor.start_child(TwitchService.TaskSupervisor, fn -> rule.handle.(msg) end)
    end

    if matched? and Map.get(rule, :halt, false), do: :ok, else: run_rules(rest, msg)
  end

  defp remember(state, id) do
    order = :queue.in(id, state.order)
    seen = MapSet.put(state.seen, id)

    if MapSet.size(seen) > @max_seen do
      {{:value, oldest}, order} = :queue.out(order)
      %{seen: MapSet.delete(seen, oldest), order: order}
    else
      %{seen: seen, order: order}
    end
  end

  @doc "Turns the raw EventSub chat event into a flat map that is easy to match on."
  def normalize(event) do
    text = get_in(event, ["message", "text"]) || ""
    roles = for b <- event["badges"] || [], do: b["set_id"]

    %{
      id: event["message_id"],
      text: text,
      user_id: event["chatter_user_id"],
      user_login: event["chatter_user_login"],
      user_name: event["chatter_user_name"],
      roles: roles,
      type: event["message_type"],
      reply?: not is_nil(event["reply"]),
      cheer: event["cheer"],
      reward_id: event["channel_points_custom_reward_id"],
      command: parse_command(text),
      raw: event
    }
  end

  defp parse_command("!" <> rest) do
    case String.split(rest, ~r/\s+/, trim: true) do
      [cmd | args] -> {String.downcase(cmd), args}
      [] -> nil
    end
  end

  defp parse_command(_), do: nil
end
