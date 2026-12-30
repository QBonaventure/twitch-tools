defmodule TwitchService.AudioTest do
  use TwitchTools.DataCase

  alias TwitchService.Audio
  alias TwitchService.Audio.{Files, Player}

  @device %{id: "wasapi/{abc}", name: "VBMatrix In 4 (VB-Audio Matrix VAIO)"}

  setup do
    dir = Path.join(System.tmp_dir!(), "sounds-#{System.unique_integer([:positive])}")
    File.mkdir_p!(dir)
    File.write!(Path.join(dir, "ping.wav"), "x")
    File.write!(Path.join(dir, "list.m3u"), "x")

    previous = Application.get_env(:twitch_tools, Audio, [])
    # `true` stands in for mpv: it accepts anything and exits
    Application.put_env(:twitch_tools, Audio, sounds_dir: dir, player: "true")

    on_exit(fn ->
      Application.put_env(:twitch_tools, Audio, previous)
      File.rm_rf!(dir)
    end)
  end

  test "base volume defaults to 100, is saved and stays within 0..200" do
    assert Audio.base_volume() == 100
    assert :ok = Audio.set_base_volume(150)
    assert :ok = Audio.set_base_volume(40)
    assert Audio.base_volume() == 40
    assert {:error, :invalid_volume} = Audio.set_base_volume(201)
    assert {:error, :invalid_volume} = Audio.set_base_volume(-1)
  end

  test "call volume is relative to the base volume and capped" do
    assert Audio.effective_volume(50, 80) == 40
    assert Audio.effective_volume(200, 200) == 200
  end

  test "plays only to enabled outputs, found by id, label or name" do
    assert {:error, :output_not_enabled} = Audio.play("ping.wav", @device.id)

    {:ok, _} = Audio.set_enabled(@device, true)
    {:ok, _} = Audio.set_label(@device, "  to stream only ")

    for output <- [@device.id, "to stream only", @device.name] do
      assert :ok = Audio.play("ping.wav", output, 80)
    end

    {:ok, _} = Audio.set_enabled(@device, false)
    assert {:error, :output_not_enabled} = Audio.play("ping.wav", "to stream only")
  end

  test "a name shared by two enabled devices is ambiguous" do
    {:ok, _} = Audio.set_enabled(@device, true)
    {:ok, _} = Audio.set_enabled(%{@device | id: "wasapi/{def}"}, true)
    assert {:error, :ambiguous_output} = Audio.play("ping.wav", @device.name)
  end

  test "labels are unique, blank removes them" do
    {:ok, _} = Audio.set_label(@device, "stream")
    assert {:error, changeset} = Audio.set_label(%{id: "other/x", name: "Other"}, "stream")
    assert %{label: [_]} = errors_on(changeset)
    assert {:ok, %{label: nil}} = Audio.set_label(@device, "   ")
  end

  test "rejects bad volumes and files" do
    assert {:error, :invalid_volume} = Audio.play("ping.wav", "x", 300)
    assert {:error, :file_not_found} = Audio.play("nope.wav", "x")
    assert {:error, :file_not_found} = Audio.play("../ping.wav", "x")
    assert {:error, :unsupported_file} = Audio.play("list.m3u", "x")
    assert {:ok, path} = Files.resolve("ping.wav")
    assert {:ok, ^path} = Files.resolve(path)
  end

  test "parses mpv's device list, Windows line endings included" do
    output =
      "List of detected audio devices:\r\n" <>
        "  'auto' (Autoselect device)\r\n" <>
        "  'wasapi/{abc}' (VBMatrix In 4 (VB-Audio Matrix VAIO))\r\n" <>
        "  'openal' (Default (openal))\r\n"

    assert Player.parse_devices(output) == [@device]
  end

  test "converts our linear volume to mpv's cubic one" do
    assert "--volume=100.00" in Player.args("a.wav", "d/x", 100)
    assert "--volume=125.99" in Player.args("a.wav", "d/x", 200)
    assert "--volume=0.00" in Player.args("a.wav", "d/x", 0)
  end
end
