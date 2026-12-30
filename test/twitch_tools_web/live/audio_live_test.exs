defmodule TwitchToolsWeb.AudioLiveTest do
  use TwitchToolsWeb.ConnCase

  import Phoenix.LiveViewTest

  alias TwitchService.Audio

  setup do
    player = Path.join(System.tmp_dir!(), "fake-mpv-#{System.unique_integer([:positive])}")
    File.write!(player, "#!/bin/sh\necho \"  'pulse/four' (VBMatrix In 4)\"\n")
    File.chmod!(player, 0o755)

    previous = Application.get_env(:twitch_tools, Audio, [])
    Application.put_env(:twitch_tools, Audio, player: player)

    on_exit(fn ->
      Application.put_env(:twitch_tools, Audio, previous)
      File.rm!(player)
    end)

    broadcaster_id = Application.fetch_env!(:twitch_tools, TwitchService)[:broadcaster_id]
    %{broadcaster_id: broadcaster_id}
  end

  test "sends visitors to log in", %{conn: conn} do
    assert {:error, {:redirect, %{to: "/oauth2/authorize"}}} = live(conn, "/dashboard/audio")
  end

  test "keeps other users out", %{conn: conn} do
    conn = init_test_session(conn, user_id: "someone-else")
    assert {:error, {:redirect, %{to: "/oauth2/authorize"}}} = live(conn, "/dashboard/audio")
  end

  test "enables, renames and sets the base volume", %{conn: conn, broadcaster_id: id} do
    conn = init_test_session(conn, user_id: id)
    {:ok, view, _html} = live(conn, "/dashboard/audio")
    assert render_async(view) =~ "VBMatrix In 4"

    view |> element("#output-0 input[type=checkbox]") |> render_click()
    view |> form("#rename-0", %{label: "to stream only"}) |> render_submit()
    view |> form("#base-volume", %{volume: "130"}) |> render_change()

    assert [%{label: "to stream only", enabled: true}] = Audio.enabled_outputs()
    assert Audio.base_volume() == 130
  end
end
