defmodule TwitchToolsWeb.AuthController do
  use TwitchToolsWeb, :controller

  alias TwitchService.{OAuth, TokenStore}
  alias TwitchToolsWeb.Plugs.RequireOwner

  def authorize(conn, _params) do
    redirect(conn, external: OAuth.authorize_url())
  end

  def callback(conn, %{"code" => code}) do
    with {:ok, token} <- OAuth.exchange_code(code),
         {:ok, user_id} <- validate(token["access_token"]),
         #true <- RequireOwner.allowed?(user_id) || {:error, "This account may not sign in."},
         {:ok, _} <- TokenStore.put(user_id, token) do
      conn
      |> configure_session(renew: true)
      |> put_session(:user_id, user_id)
      |> redirect(to: "/dashboard")
    else
      {:error, reason} ->
        IO.inspect reason
        fail(conn, reason)
    end
  end

  def callback(conn, _params), do: fail(conn, "Authorization refused.")

  defp validate(access_token) do
    case Req.get("https://id.twitch.tv/oauth2/validate",
           headers: [{"authorization", "OAuth " <> access_token}]
         ) do
      {:ok, %{status: 200, body: %{"user_id" => user_id}}} -> {:ok, user_id}
      _ -> {:error, "Could not validate the Twitch token."}
    end
  end

  defp fail(conn, reason) do
    message = if is_binary(reason), do: reason, else: "Sign in failed: #{inspect(reason)}"

    conn
    |> put_flash(:error, message)
    |> redirect(to: "/")
  end
end
