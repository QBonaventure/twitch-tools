defmodule TwitchService.Audio do
  @moduledoc """
  Plays local sound files on the system audio devices enabled on the dashboard
  (`/dashboard/audio`).

      TwitchService.Audio.play("airhorn.mp3", "to stream only", 80)

  Volumes are percentages from 0 to 200, where 100 leaves the file untouched and
  200 doubles its amplitude (+6 dB, loud files may clip). The volume given to
  `play/3` is relative to the base volume: base 50 and volume 80 plays at 40.
  The result is capped at 200.

  Playback is done by mpv, see `TwitchService.Audio.Player`.
  """
  import Ecto.Query

  alias TwitchService.Audio.{Files, Output, Player, Settings}
  alias TwitchTools.Repo

  @max_volume 200

  @type output :: %{
          id: String.t(),
          name: String.t(),
          label: String.t() | nil,
          enabled: boolean(),
          connected: boolean()
        }

  defguardp is_volume(v) when is_number(v) and v >= 0 and v <= @max_volume

  @doc """
  Starts playing `file` on `output` and returns without waiting for the end.
  Sounds may overlap.

    * `file` - a name inside the sounds folder, or an absolute path
    * `output` - the label given on the dashboard, the device id, or the system
      device name if only one enabled device has it
    * `volume` - 0 to 200, relative to the base volume

  Errors found before starting are returned. Errors from the player itself (for
  example a device that has been unplugged) are logged.
  """
  @spec play(String.t(), String.t(), number()) ::
          :ok
          | {:error,
             :invalid_volume
             | :file_not_found
             | :unsupported_file
             | :output_not_enabled
             | :ambiguous_output
             | :player_not_found}
  def play(file, output, volume \\ 100)

  def play(file, output, volume) when is_volume(volume) do
    with {:ok, path} <- Files.resolve(file),
         {:ok, device_id} <- find_enabled(output) do
      Player.play(path, device_id, effective_volume(base_volume(), volume))
    end
  end

  def play(_file, _output, _volume), do: {:error, :invalid_volume}

  @doc """
  Like `play/3`, but returns the port running the player, owned by the caller.
  It receives `{port, {:data, text}}` and, at the end, `{port, {:exit_status, status}}`.
  """
  def open(file, output, volume \\ 100)

  def open(file, output, volume) when is_volume(volume) do
    with {:ok, path} <- Files.resolve(file),
         {:ok, device_id} <- find_enabled(output) do
      Player.open(path, device_id, effective_volume(base_volume(), volume))
    end
  end

  def open(_file, _output, _volume), do: {:error, :invalid_volume}

  @doc "Plays a short beep, to find out which device is which. Works on disabled devices too."
  def test_output(device_id), do: Player.beep(device_id, effective_volume(base_volume(), 100))

  @doc false
  def effective_volume(base, volume), do: min(base * volume / 100, @max_volume)

  @doc "The base volume, 100 until changed."
  @spec base_volume() :: 0..200
  def base_volume do
    case Repo.get(Settings, 1) do
      nil -> 100
      settings -> settings.base_volume
    end
  end

  @spec set_base_volume(integer()) :: :ok | {:error, :invalid_volume}
  def set_base_volume(volume) when is_integer(volume) and is_volume(volume) do
    Repo.insert!(%Settings{id: 1, base_volume: volume},
      on_conflict: {:replace, [:base_volume, :updated_at]},
      conflict_target: :id
    )

    :ok
  end

  def set_base_volume(_volume), do: {:error, :invalid_volume}

  @doc """
  Every device the system reports, with its saved settings, followed by saved
  devices that are not connected right now.
  """
  @spec list_outputs() :: {:ok, [output()]} | {:error, term()}
  def list_outputs do
    with {:ok, devices} <- Player.list_devices() do
      saved = Map.new(Repo.all(Output), &{&1.device_id, &1})

      connected =
        Enum.map(devices, fn %{id: id, name: name} ->
          row = saved[id]

          %{
            id: id,
            name: name,
            label: row && row.label,
            enabled: row != nil and row.enabled,
            connected: true
          }
        end)

      ids = MapSet.new(devices, & &1.id)

      missing =
        for {id, row} <- saved,
            not MapSet.member?(ids, id),
            row.enabled or row.label != nil do
          %{id: id, name: row.name, label: row.label, enabled: row.enabled, connected: false}
        end

      {:ok, connected ++ Enum.sort_by(missing, & &1.name)}
    end
  end

  @doc "Saved outputs that can be played to."
  def enabled_outputs do
    Repo.all(from o in Output, where: o.enabled, order_by: [o.label, o.name])
  end

  @doc "Makes a device (an entry of `list_outputs/0`) available, or not."
  def set_enabled(%{id: id, name: name}, enabled) when is_boolean(enabled) do
    save(id, name, %{enabled: enabled})
  end

  @doc "Renames a device. A blank label brings back the system name."
  def set_label(%{id: id, name: name}, label) do
    save(id, name, %{label: label})
  end

  defp save(device_id, name, changes) do
    (Repo.get(Output, device_id) || %Output{device_id: device_id})
    |> Output.changeset(Map.put(changes, :name, name))
    |> Repo.insert_or_update()
  end

  # The device id wins over a label, and a label over a system name.
  defp find_enabled(output) do
    outputs = enabled_outputs()

    matches =
      Enum.find_value([:device_id, :label, :name], [], fn key ->
        case Enum.filter(outputs, &(Map.fetch!(&1, key) == output)) do
          [] -> nil
          found -> found
        end
      end)

    case matches do
      [%Output{device_id: id}] -> {:ok, id}
      [] -> {:error, :output_not_enabled}
      _several -> {:error, :ambiguous_output}
    end
  end
end
