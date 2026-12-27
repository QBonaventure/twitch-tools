defmodule TwitchService.Helix.Chat do
  @moduledoc "Chat messages, always sent by the bot account."
  require Logger
  alias TwitchService.{Helix, OAuth}

  def send_message(message) do
    config = OAuth.config()

    body = %{
      broadcaster_id: config[:broadcaster_id],
      sender_id: config[:bot_id],
      message: String.slice(message, 0, 500)
    }

    case Helix.make_request(:post, :bot, "/chat/messages", body) do
      {:ok, %{"data" => [%{"is_sent" => false} = result]}} ->
        Logger.warning("Chat message dropped: #{inspect(result["drop_reason"])}")
        {:error, :dropped}

      other ->
        other
    end
  end
end
