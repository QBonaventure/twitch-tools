defmodule TwitchService.EventSub.Client do
  @moduledoc """
  One WebSocket connection to Twitch EventSub.

  - On `session_welcome` it creates the chat, redemption and stream subscriptions
    (Twitch closes the socket if you don't subscribe within 10 seconds).
  - On `session_reconnect` it asks the Manager to open the new URL.
  - On `notification` it forwards the event to the Broker.
  - A watchdog closes the socket if Twitch stops sending keepalives.
  """
  use WebSockex
  require Logger

  @default_url "wss://eventsub.wss.twitch.tv/ws"
  @helix_subscriptions "https://api.twitch.tv/helix/eventsub/subscriptions"

  def default_url, do: @default_url

  @spec config() :: keyword()
  def config do
    Application.fetch_env!(:twitch_tools, TwitchService)
  end


  @doc "Starts a connection (not linked: the Manager monitors it)."
  def start(url, manager, opts \\ []) do
    state = %{
      manager: manager,
      subscribe?: Keyword.get(opts, :subscribe, true),
      keepalive_ms: 15_000,
      timer: nil
    }

    WebSockex.start(url, __MODULE__, state)
  end

  ## Frames

  @impl true
  def handle_frame({:text, raw}, state) do
    state = reset_timer(state)

    case Jason.decode(raw) do
      {:ok, %{"metadata" => %{"message_type" => type}} = msg} -> handle_message(type, msg, state)
      _ -> {:ok, state}
    end
  end

  def handle_frame(_other, state), do: {:ok, state}

  defp handle_message("session_welcome", %{"payload" => %{"session" => session}}, state) do
    timeout = session["keepalive_timeout_seconds"] || 10
    state = reset_timer(%{state | keepalive_ms: timeout * 1000 + 5_000})

    if state.subscribe? do
      parent = self()

      Task.start(fn ->
        case subscribe(session["id"]) do
          :ok -> send(parent, :subscribed)
          {:error, reason} -> send(parent, {:subscribe_failed, reason})
        end
      end)
    else
      # Reconnect case: Twitch carries the subscriptions over to the new session.
      send(state.manager, {:connected, self()})
    end

    {:ok, state}
  end

  defp handle_message("session_keepalive", _msg, state), do: {:ok, state}

  defp handle_message("session_reconnect", %{"payload" => %{"session" => %{"reconnect_url" => url}}}, state) do
    Logger.info("EventSub: Twitch asked us to reconnect")
    send(state.manager, {:reconnect, url})
    {:ok, state}
  end

  defp handle_message("notification", %{"metadata" => meta, "payload" => %{"event" => event}}, state) do
    TwitchService.Chat.Broker.publish(meta["subscription_type"], meta["message_id"], event)
    {:ok, state}
  end

  defp handle_message("revocation", %{"payload" => payload}, state) do
    Logger.error("EventSub: subscription revoked: #{inspect(payload["subscription"])}")
    {:ok, state}
  end

  defp handle_message(type, _msg, state) do
    Logger.debug("EventSub: ignoring message type #{type}")
    {:ok, state}
  end

  ## Process messages

  @impl true
  def handle_info(:subscribed, state) do
    Logger.info("EventSub: subscribed")
    send(state.manager, {:connected, self()})
    {:ok, state}
  end

  def handle_info({:subscribe_failed, reason}, state) do
    Logger.error("EventSub: subscription failed: #{inspect(reason)}")
    {:close, state}
  end

  def handle_info(:keepalive_timeout, state) do
    Logger.warning("EventSub: no message within keepalive window, closing")
    {:close, state}
  end

  def handle_info(:close_now, state), do: {:close, state}
  def handle_info(_other, state), do: {:ok, state}

  @impl true
  def handle_disconnect(_status, state) do
    # No auto-reconnect here: the process exits and the Manager reconnects.
    {:ok, state}
  end

  ## Helpers

  defp reset_timer(state) do
    if state.timer, do: Process.cancel_timer(state.timer)
    %{state | timer: Process.send_after(self(), :keepalive_timeout, state.keepalive_ms)}
  end

  # Chat first, then what the game needs. A missing scope (403) on one of the
  # game's subscriptions is logged but does not take the chat down with it.
  defp subscribe(session_id) do
    id = config()[:broadcaster_id]
    broadcaster = %{broadcaster_user_id: id}

    subscriptions = [
      # user_id must be the user the token belongs to
      {"channel.chat.message", %{broadcaster_user_id: id, user_id: id}},
      {"channel.channel_points_custom_reward_redemption.add", broadcaster},
      {"stream.online", broadcaster},
      {"stream.offline", broadcaster},
      # for the dashboard's event list
      {"channel.follow", %{broadcaster_user_id: id, moderator_user_id: id}, "2"},
      {"channel.subscribe", broadcaster},
      {"channel.subscription.gift", broadcaster},
      {"channel.subscription.message", broadcaster},
      {"channel.cheer", broadcaster},
      {"channel.raid", %{to_broadcaster_user_id: id}}
    ]

    case TwitchService.TokenStore.fetch_access_token(id) do
      {:ok, token} ->
        Enum.reduce_while(subscriptions, :ok, fn subscription, :ok ->
          {type, condition, version} =
            case subscription do
              {type, condition} -> {type, condition, "1"}
              full -> full
            end

          case create_subscription(type, condition, version, session_id, token) do
            :ok ->
              {:cont, :ok}

            {:error, {403, body}} when type != "channel.chat.message" ->
              Logger.error("EventSub: not allowed to subscribe to #{type}: #{inspect(body)}")
              {:cont, :ok}

            {:error, reason} ->
              {:halt, {:error, {type, reason}}}
          end
        end)

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp create_subscription(type, condition, version, session_id, token) do
    body = %{
      type: type,
      version: version,
      condition: condition,
      transport: %{method: "websocket", session_id: session_id}
    }

    result =
      Req.post(@helix_subscriptions,
        json: body,
        auth: {:bearer, token},
        headers: [{"client-id", config()[:client_id]}]
      )

    case result do
      {:ok, %{status: status}} when status in 200..299 -> :ok
      {:ok, %{status: status, body: body}} -> {:error, {status, body}}
      {:error, reason} -> {:error, reason}
    end
  end
end
