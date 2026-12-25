defmodule TwitchToolsWeb.Plugs.RequireOwner do
  @moduledoc """
  Lets only the broadcaster in. This is the single place that decides who may
  use the dashboard: open it up to moderators here later.
  """
  import Plug.Conn
  import Phoenix.Controller, only: [redirect: 2]

  def init(opts), do: opts

  def call(conn, _opts) do
    if allowed?(get_session(conn, :user_id)) do
      conn
    else
      conn |> redirect(to: "/oauth2/authorize") |> halt()
    end
  end

  def allowed?(user_id) do
    is_binary(user_id) and user_id == TwitchService.OAuth.config()[:broadcaster_id]
  end
end
