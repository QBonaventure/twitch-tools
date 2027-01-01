defmodule TwitchToolsWeb.Boxes.StreamTest do
  use TwitchToolsWeb.ConnCase

  import Phoenix.LiveViewTest

  setup do
    Application.put_env(:twitch_tools, :broadcaster_login, "some_channel")
    on_exit(fn -> Application.delete_env(:twitch_tools, :broadcaster_login) end)
  end

  test "shows the player of the broadcaster's channel", %{conn: conn} do
    {:ok, view, _html} = live_isolated(conn, TwitchToolsWeb.Boxes.Stream)
    assert render_async(view) =~ ~s(data-channel="some_channel")
  end
end
