defmodule TwitchService.Audio.Player do
  @moduledoc """
  The only module that knows about mpv (https://mpv.io).

  When the app runs in WSL, the Windows mpv is used (`mpv.com`/`mpv.exe`),
  because Linux programs cannot see the Windows audio devices. The `MPV_PATH`
  environment variable points to a specific executable.
  """
  require Logger

  @beep "av://lavfi:sine=frequency=880:duration=0.4"

  @doc "The system's audio devices, as `%{id: ..., name: ...}`."
  def list_devices do
    with {:ok, mpv} <- executable() do
      case System.cmd(mpv, ["--no-config", "--audio-device=help"], stderr_to_stdout: true) do
        {output, 0} -> {:ok, parse_devices(output)}
        {output, status} -> {:error, {:player_failed, status, String.trim(output)}}
      end
    end
  end

  @doc false
  def parse_devices(output) do
    for line <- String.split(output, ~r/\R/),
        [_, id, name] <- [Regex.run(~r/^\s*'([^']+)' \((.*)\)\s*$/, line)],
        # ids without a "/" are aliases for "the default device", not real devices
        String.contains?(id, "/") do
      %{id: id, name: name}
    end
  end

  @doc "Plays a file, `volume` being the final 0 to 200 value."
  def play(path, device_id, volume) do
    with {:ok, mpv} <- executable(),
         {:ok, path} <- native_path(mpv, path) do
      start(mpv, path, device_id, volume)
    end
  end

  @doc "Starts a playback as a port of the calling process."
  def open(path, device_id, volume) do
    with {:ok, mpv} <- executable(),
         {:ok, path} <- native_path(mpv, path) do
      {:ok,
       Port.open({:spawn_executable, mpv}, [
         :binary,
         :exit_status,
         :stderr_to_stdout,
         args: args(path, device_id, volume)
       ])}
    end
  end

  @doc "Cuts a playback started by `open/3`. Closing the port alone would let it finish."
  def stop(port) do
    with {:os_pid, pid} <- Port.info(port, :os_pid) do
      case :os.type() do
        {:win32, _} -> System.cmd("taskkill", ["/F", "/PID", "#{pid}"], stderr_to_stdout: true)
        _ -> System.cmd("kill", ["#{pid}"], stderr_to_stdout: true)
      end
    end

    :ok
  end

  def beep(device_id, volume) do
    with {:ok, mpv} <- executable(), do: start(mpv, @beep, device_id, volume)
  end

  @doc false
  def args(source, device_id, volume) do
    [
      "--no-config",
      "--no-video",
      "--ytdl=no",
      "--msg-level=all=error",
      "--audio-device=" <> device_id,
      "--volume-max=200",
      "--volume=" <> :erlang.float_to_binary(mpv_volume(volume), decimals: 2),
      "--",
      source
    ]
  end

  # mpv's volume is cubic (gain = (v / 100) ^ 3). Ours is linear: 200 is twice
  # the amplitude, not eight times.
  defp mpv_volume(volume), do: 100 * :math.pow(volume / 100, 1 / 3)

  defp start(mpv, source, device_id, volume) do
    {:ok, _pid} =
      Task.Supervisor.start_child(TwitchService.TaskSupervisor, fn ->
        case System.cmd(mpv, args(source, device_id, volume), stderr_to_stdout: true) do
          {_output, 0} ->
            :ok

          {output, status} ->
            Logger.error("Could not play #{source} on #{device_id} (#{status}): #{output}")
        end
      end)

    :ok
  end

  def executable do
    configured = Application.get_env(:twitch_tools, TwitchService.Audio, [])[:player]
    names = if wsl?(), do: ~w(mpv.com mpv.exe mpv), else: ~w(mpv)

    case Enum.find_value(List.wrap(configured || names), &System.find_executable/1) do
      nil -> {:error, :player_not_found}
      path -> {:ok, path}
    end
  end

  def wsl?, do: match?({:unix, _}, :os.type()) and System.find_executable("wslpath") != nil

  def wslpath(flag, path) do
    case System.cmd("wslpath", [flag, path], stderr_to_stdout: true) do
      {converted, 0} -> {:ok, String.trim_trailing(converted, "\n")}
      _ -> {:error, :file_not_found}
    end
  end

  # A Windows player needs Windows paths.
  defp native_path(mpv, path) do
    if wsl?() and String.ends_with?(String.downcase(mpv), [".exe", ".com"]) do
      wslpath("-w", path)
    else
      {:ok, path}
    end
  end
end
