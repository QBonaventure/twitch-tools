defmodule TwitchToolsWeb.QueuesLiveTest do
  use TwitchToolsWeb.ConnCase

  import Phoenix.LiveViewTest

  alias TwitchService.Queues

  setup %{conn: conn} do
    Enum.each(TwitchService.Queues.Supervisor.children(), &start_supervised!/1)
    id = Application.fetch_env!(:twitch_tools, TwitchService)[:broadcaster_id]
    %{conn: init_test_session(conn, user_id: id)}
  end

  test "creates a queue with a rule, adds and skips a test item", %{conn: conn} do
    {:ok, view, _} = live(conn, "/dashboard/queues")
    [%{queue: main}] = Queues.snapshot().queues

    view |> element("#new-queue") |> render_click()

    view
    |> form("#settings", settings: %{name: "Alerts", priority: "5", exclusive: ["#{main.id}"]})
    |> render_submit()

    assert [%{queue: %{name: "Alerts"}, exclusive: [_]}, _] = Queues.snapshot().queues

    html = view |> form("#test-item", test: %{label: "Hello", seconds: "30"}) |> render_submit()
    assert html =~ "Hello"

    view |> element("button", "Skip") |> render_click()
    assert Enum.any?(Queues.snapshot().queues, &match?([%{status: "skipped"}], &1.history))
  end
end
