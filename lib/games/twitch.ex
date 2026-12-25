defmodule TwitchService.Games.Twitch do
  @moduledoc "The Helix calls the games need, made with the broadcaster's user token."
  require Logger

  alias TwitchService.TokenStore

  @base "https://api.twitch.tv/helix"
  @rewards "/channel_points/custom_rewards"
  @redemptions "/channel_points/custom_rewards/redemptions"

  def live? do
    case request(:get, "/streams", params: [user_id: broadcaster_id()]) do
      {:ok, %{"data" => data}} -> {:ok, data != []}
      error -> error
    end
  end

  @doc "Rewards this app created (the only ones it is allowed to change)."
  def manageable_rewards do
    params = [broadcaster_id: broadcaster_id(), only_manageable_rewards: true]

    case request(:get, @rewards, params: params) do
      {:ok, %{"data" => rewards}} -> {:ok, rewards}
      error -> error
    end
  end

  def create_reward(attrs) do
    case request(:post, @rewards, params: [broadcaster_id: broadcaster_id()], json: attrs) do
      {:ok, %{"data" => [reward]}} -> {:ok, reward}
      error -> error
    end
  end

  def update_reward(reward_id, attrs) do
    params = [broadcaster_id: broadcaster_id(), id: reward_id]
    request(:patch, @rewards, params: params, json: attrs)
  end

  @doc "`status` is \"FULFILLED\" or \"CANCELED\" (which refunds the viewer)."
  def set_redemption_status(reward_id, redemption_id, status) do
    params = [broadcaster_id: broadcaster_id(), reward_id: reward_id, id: redemption_id]
    request(:patch, @redemptions, params: params, json: %{status: status})
  end

  def pending_redemptions(reward_id) do
    params = [
      broadcaster_id: broadcaster_id(),
      reward_id: reward_id,
      status: "UNFULFILLED",
      first: 50
    ]

    case request(:get, @redemptions, params: params) do
      {:ok, %{"data" => data}} -> {:ok, data}
      error -> error
    end
  end

  @doc "Twitch may silently drop a whisper: `{:ok, _}` is no proof of delivery."
  def whisper(user_id, message) do
    params = [from_user_id: broadcaster_id(), to_user_id: user_id]
    request(:post, "/whispers", params: params, json: %{message: String.slice(message, 0, 500)})
  end

  def send_chat(message) do
    body = %{
      broadcaster_id: broadcaster_id(),
      sender_id: broadcaster_id(),
      message: String.slice(message, 0, 500)
    }

    case request(:post, "/chat/messages", json: body) do
      {:ok, %{"data" => [%{"is_sent" => false} = result]}} ->
        Logger.warning("Games: chat message dropped: #{inspect(result["drop_reason"])}")
        {:error, :dropped}

      other ->
        other
    end
  end

  defp broadcaster_id, do: TwitchService.OAuth.config()[:broadcaster_id]

  # Retries once with a refreshed token when Twitch answers 401.
  defp request(method, path, opts, retry? \\ true) do
    with {:ok, token} <- TokenStore.fetch_access_token(broadcaster_id()) do
      options =
        [
          method: method,
          url: @base <> path,
          auth: {:bearer, token},
          headers: [{"client-id", TwitchService.OAuth.client_id()}],
          retry: false,
          receive_timeout: 5_000
        ] ++ opts ++ Application.get_env(:twitch_tools, :games_req_options, [])

      case Req.request(options) do
        {:ok, %{status: status, body: body}} when status in 200..299 ->
          {:ok, body}

        {:ok, %{status: 401}} when retry? ->
          with {:ok, _} <- TokenStore.refresh(broadcaster_id()) do
            request(method, path, opts, false)
          end

        {:ok, %{status: status, body: body}} ->
          Logger.error("Games: #{method} #{path} returned #{status}: #{inspect(body)}")
          {:error, {:api_error, status}}

        {:error, reason} ->
          Logger.error("Games: #{method} #{path} failed: #{inspect(reason)}")
          {:error, reason}
      end
    end
  end
end
