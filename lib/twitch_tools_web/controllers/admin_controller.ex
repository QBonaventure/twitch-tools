defmodule TwitchToolsWeb.AdminController do
    use TwitchToolsWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end

  def dashboard(conn, _params) do
    with user_id when is_binary(user_id) <- get_session(conn, :user_id),
        {:ok, access_token} <- TwitchService.TokenStore.fetch_access_token(user_id),
        {:ok, %{"data" => subscriptions}} <-
          TwitchService.OAuth.request(
            "https://api.twitch.tv/helix/subscriptions?broadcaster_id=" <> user_id,
            access_token
          ) do
      render(conn, :dashboard, subscriptions: subscriptions, user_id: user_id)
    else
      # not logged in, or no token for this user
      nil -> redirect(conn, to: "/oauth2/authorize")
      {:error, :not_found} -> redirect(conn, to: "/oauth2/authorize")

      {:error, reason} ->
        conn
        |> put_flash(:error, "Twitch error: #{inspect(reason)}")
        |> redirect(to: "/")
    end
  end

end
