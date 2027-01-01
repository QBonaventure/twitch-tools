defmodule TwitchToolsWeb.DashboardLiveTest do
  use TwitchToolsWeb.ConnCase

  import Phoenix.LiveViewTest

  alias TwitchService.Dashboard

  setup %{conn: conn} do
    Enum.each(TwitchService.Queues.Supervisor.children(), &start_supervised!/1)
    id = Application.fetch_env!(:twitch_tools, TwitchService)[:broadcaster_id]
    %{conn: init_test_session(conn, user_id: id)}
  end

  test "is locked until edit mode, then changes are saved", %{conn: conn} do
    {:ok, view, html} = live(conn, "/dashboard/live")
    assert html =~ "Edit layout"
    refute has_element?(view, "#choose-2")

    render_click(view, "close", %{"pane" => "2"})
    assert Dashboard.load() == Dashboard.Layout.default()

    view |> element("#toggle-edit") |> render_click()
    view |> form("#choose-2", box: "events") |> render_change()
    view |> element("#pane-2 button[title=Close]") |> render_click()

    refute Jason.encode!(Dashboard.load()) =~ ~s("id":2,)
  end

  test "keeps a pane whose plugin is gone", %{conn: conn} do
    Dashboard.save(Dashboard.Layout.leaf(1, "gone"))
    {:ok, _view, html} = live(conn, "/dashboard/live")
    assert html =~ "plugin is not installed"
  end
end
