defmodule TwitchService.Helix.Whispers do
  @moduledoc "Whispers, always sent by the bot account."
  alias TwitchService.{Helix, OAuth}

  @doc "`{:ok, %{}}` means Twitch accepted it, which does not prove it was delivered."
  def send_whisper(to_user_id, message) do
    query = URI.encode_query(from_user_id: OAuth.config()[:bot_id], to_user_id: to_user_id)
    body = %{message: String.slice(message, 0, 500)}

    Helix.make_request(:post, :bot, "/whispers?" <> query, body)
  end

end
