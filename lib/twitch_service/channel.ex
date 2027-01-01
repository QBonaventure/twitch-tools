defmodule TwitchService.Channel do
  @moduledoc "The broadcaster's channel."
  alias TwitchService.{Helix, OAuth}

  @doc "Its login name, as found in the channel's address. Asked to Twitch once."
  def login do
    case Application.get_env(:twitch_tools, :broadcaster_login) ||
           :persistent_term.get(__MODULE__, nil) do
      nil -> fetch()
      login -> {:ok, login}
    end
  end

  defp fetch do
    params = %{"id" => OAuth.config()[:broadcaster_id]}

    case Helix.make_request(:get, :broadcaster, "/users", params) do
      {:ok, %{"data" => [%{"login" => login} | _]}} ->
        :persistent_term.put(__MODULE__, login)
        {:ok, login}

      {:ok, _} ->
        {:error, :not_found}

      error ->
        error
    end
  end
end
