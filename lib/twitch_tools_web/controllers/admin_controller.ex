defmodule TwitchToolsWeb.AdminController do
    use TwitchToolsWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end

  def dashboard(conn, _params) do
    user_id = get_session(conn, :user_id)
    {:ok, %{access_token: access_token}} = TwitchService.TokenStore.get(user_id)

    case TwitchService.OAuth.request("https://api.twitch.tv/helix/subscriptions?broadcaster_id="<>user_id, access_token) do
      {:ok, %{"data" => subscriptions}} ->
        render(conn, "dashboard.html", subscriptions: subscriptions, user_id: user_id)

      {:error, error} ->
        conn
        |> put_flash(:error, error)
        |> redirect(to: "/")
    end
  end

end
