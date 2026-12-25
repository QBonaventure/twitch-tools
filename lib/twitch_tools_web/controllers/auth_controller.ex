defmodule TwitchToolsWeb.AuthController do
  alias TwitchService.TokenStore
  alias TwitchService.OAuth
  use TwitchToolsWeb, :controller


  def authorize(conn, _params) do
    redirect(conn, external: OAuth.authorize_url())
  end

  def callback(conn, %{"code" => code}) do
    case OAuth.exchange_code(code) do
      {:ok, access_token} ->
        {:ok, %{body: body}} = HTTPoison.get("https://id.twitch.tv/oauth2/validate", [{"Authorization", "OAuth "<>access_token["access_token"]}])
        %{"user_id" => user_id} = Jason.decode!(body)
        TokenStore.put(user_id, access_token)

        conn
        |> put_session(:user_id, user_id)
        |> redirect(to: "/dashboard")

      {:error, error} ->
        conn
        |> put_flash(:error, error)
        |> redirect(to: "/")
    end
  end
end
