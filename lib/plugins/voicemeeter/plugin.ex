defmodule TwitchService.Plugins.Voicemeeter do
  @moduledoc """
  Controls Voicemeeter through the VB-Audio Remote API.

  The API is exposed by a Windows DLL. When Twitch Tools runs under WSL, the
  client starts Windows PowerShell through WSL interop to call that DLL.
  """
  @behaviour TwitchService.Plugins.Plugin

  alias TwitchService.Plugins.Voicemeeter.Client

  @doc "Returns the running Voicemeeter edition and connection status."
  def status(connection) do
    with_client(connection, &Client.request(&1, "status"))
  end

  @doc """
  Starts a Voicemeeter edition through the Remote API.
  Type: 1 = Standard, 2 = Banana, 3 = Potato.
  """
  def run_voicemeeter(connection, type) when type in [1, 2, 3] do
    with_client(connection, fn client ->
      Client.request(client, "run", %{"type" => type})
    end)
  end

  @doc """
  Reads a Voicemeeter floating-point parameter.

  The connection is its configured name or database ID.
  """
  def get_parameter(connection, parameter) when is_binary(parameter) do
    with_client(connection, &Client.request(&1, "get", %{"parameter" => parameter}))
  end

  @doc """
  Sets a Voicemeeter floating-point parameter.

  See the Remote API parameter reference for supported names and value ranges.
  """
  def set_parameter(connection, parameter, value)
      when is_binary(parameter) and is_number(value) do
    with_client(connection, fn client ->
      Client.request(client, "set", %{"parameter" => parameter, "value" => value})
    end)
  end

  @doc "Reads a strip's mute state."
  def get_strip_mute(connection, strip) do
    get_parameter(connection, "Strip[#{strip}].Mute")
    |> boolean_parameter()
  end

  @doc "Mutes or unmutes a strip."
  def set_strip_mute(connection, strip, muted) when is_boolean(muted) do
    set_parameter(connection, "Strip[#{strip}].Mute", if(muted, do: 1.0, else: 0.0))
  end

  @doc "Toggles a strip's mute state."
  def toggle_strip_mute(connection, strip) do
    with {:ok, muted} <- get_strip_mute(connection, strip) do
      set_strip_mute(connection, strip, not muted)
    end
  end

  @doc "Reads a bus's mute state."
  def get_bus_mute(connection, bus) do
    get_parameter(connection, "Bus[#{bus}].Mute")
    |> boolean_parameter()
  end

  @doc "Mutes or unmutes a bus."
  def set_bus_mute(connection, bus, muted) when is_boolean(muted) do
    set_parameter(connection, "Bus[#{bus}].Mute", if(muted, do: 1.0, else: 0.0))
  end

  @doc "Toggles a bus's mute state."
  def toggle_bus_mute(connection, bus) do
    with {:ok, muted} <- get_bus_mute(connection, bus) do
      set_bus_mute(connection, bus, not muted)
    end
  end

  @doc "Sets a strip's gain in dB."
  def set_strip_gain(connection, strip, gain) when is_number(gain) do
    set_parameter(connection, "Strip[#{strip}].Gain", gain)
  end

  @doc "Sets a bus's gain in dB."
  def set_bus_gain(connection, bus, gain) when is_number(gain) do
    set_parameter(connection, "Bus[#{bus}].Gain", gain)
  end

  @doc """
  Executes a Voicemeeter parameter script. This supports string-valued parameters,
  relative assignments and multi-parameter updates from the Remote API.
  """
  def set_parameters(connection, script) when is_binary(script) do
    with_client(connection, fn client ->
      Client.request(client, "script", %{"script" => script})
    end)
  end

  @doc "Runs a Voicemeeter special command (for example, Command.Show or Command.Restart)."
  def command(connection, name, value \\ 1.0) when is_binary(name) and is_number(value) do
    set_parameter(connection, name, value)
  end

  @doc "Returns whether Voicemeeter parameters have changed since the last check."
  def parameters_dirty?(connection) do
    with_client(connection, &Client.request(&1, "parameters_dirty"))
    |> boolean_dirty()
  end

  @doc "Returns whether MacroButton states have changed since the last check."
  def macro_buttons_dirty?(connection) do
    with_client(connection, &Client.request(&1, "macro_dirty"))
    |> boolean_dirty()
  end

  @doc "Reads a MacroButton state (0-based logical button index)."
  def macro_button_status(connection, button) when is_integer(button) and button >= 0 do
    with_client(connection, &Client.request(&1, "macro_get", %{"button" => button}))
    |> value_result()
  end

  @doc "Sets a MacroButton state (0 = released, 1 = pressed)."
  def set_macro_button_status(connection, button, value)
      when is_integer(button) and button >= 0 and is_number(value) do
    with_client(connection, fn client ->
      Client.request(client, "macro_set", %{"button" => button, "value" => value})
    end)
  end

  @doc "Lists audio input devices available to Voicemeeter."
  def input_devices(connection) do
    with_client(connection, &Client.request(&1, "input_devices"))
    |> devices_result()
  end

  @doc "Lists audio output devices available to Voicemeeter."
  def output_devices(connection) do
    with_client(connection, &Client.request(&1, "output_devices"))
    |> devices_result()
  end

  @doc "Reads a real-time level meter. Types and channel indexes follow the Remote API."
  def level(connection, type, channel)
      when is_integer(type) and is_integer(channel) do
    with_client(connection, fn client ->
      Client.request(client, "level", %{"type" => type, "channel" => channel})
    end)
    |> value_result()
  end

  defp with_client(connection, fun) do
    case TwitchService.Plugins.client(connection) do
      {:ok, __MODULE__, client} -> fun.(client)
      {:ok, _plugin, _client} -> {:error, :wrong_plugin}
      {:error, reason} -> {:error, reason}
    end
  end

  defp boolean_parameter({:ok, %{"value" => value}}), do: {:ok, value >= 0.5}
  defp boolean_parameter(error), do: error

  defp boolean_dirty({:ok, %{"dirty" => dirty}}), do: {:ok, dirty}
  defp boolean_dirty(error), do: error

  defp value_result({:ok, %{"value" => value}}), do: {:ok, value}
  defp devices_result({:ok, %{"devices" => devices}}), do: {:ok, devices}
  defp devices_result(error), do: error
  defp value_result(error), do: error

  @impl true
  def id, do: "voicemeeter"

  @impl true
  def name, do: "Voicemeeter"

  @impl true
  def config_fields do
    [
      %{
        key: "dll_path",
        label: "Remote API DLL",
        type: :text,
        default: "C:\\Program Files (x86)\\VB\\Voicemeeter\\VoicemeeterRemote64.dll",
        help: "Windows path to VoicemeeterRemote64.dll"
      }
    ]
  end

  @impl true
  def actions do
    [
      %{
        id: "set_strip_mute",
        label: "Mute or unmute a strip",
        fields: [
          %{key: "strip", label: "Strip", type: :choice},
          %{key: "muted", label: "Muted", type: :boolean}
        ]
      }
    ]
  end

  @impl true
  def start_client(config, owner), do: Client.start_link(config, owner)

  @impl true
  def perform(client, "set_strip_mute", %{"strip" => strip, "muted" => muted} = params)
      when is_boolean(muted) do
    with {:ok, type} <- running_type(client),
         {:ok, index} <- strip_index(strip, type),
         parameter = "Strip[#{index}].Mute",
         {:ok, %{"value" => previous}} <-
           Client.request(client, "get", %{"parameter" => parameter}),
         {:ok, _} <-
           Client.request(client, "set", %{
             "parameter" => parameter,
             "value" => if(muted, do: 1.0, else: 0.0)
           }) do
      {:ok, {"set_strip_mute", Map.put(params, "muted", previous >= 0.5)}}
    end
  end

  def perform(_client, _action, _params), do: {:error, "unknown action or missing values"}

  @impl true
  def options(client, "set_strip_mute", _params) do
    case running_type(client) do
      {:ok, type} -> %{"strip" => Enum.map(0..(strip_count(type) - 1), &Integer.to_string/1)}
      _ -> %{"strip" => []}
    end
  end

  def options(_client, _action, _params), do: %{}

  defp running_type(client) do
    case Client.request(client, "status") do
      {:ok, %{"running" => true, "type" => type}} when type in [1, 2, 3] ->
        {:ok, type}

      {:ok, %{"running" => false}} ->
        {:error, "Voicemeeter is not running"}

      {:ok, %{"running" => true}} ->
        {:error, "could not detect the Voicemeeter edition"}

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp strip_index(value, type) do
    strip_count = strip_count(type)

    case Integer.parse(value) do
      {index, ""} when index >= 0 and index < strip_count -> {:ok, index}
      _ -> {:error, "invalid strip"}
    end
  end

  # The Remote API uses three, five or eight input strips depending on edition.
  defp strip_count(1), do: 3
  defp strip_count(2), do: 5
  defp strip_count(3), do: 8
end
