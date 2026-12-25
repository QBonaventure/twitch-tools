defmodule TwitchToolsWeb.PageController do
  use TwitchToolsWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
