defmodule TwitchService.Plugins.Voicemeeter do
  @moduledoc """
  Controls Voicemeeter through the VB-Audio Remote API.

  The API is exposed by a Windows DLL. When Twitch Tools runs under WSL, the
  client starts Windows PowerShell through WSL interop to call that DLL.
  """
  @behaviour TwitchService.Plugins.Plugin

  alias TwitchService.Plugins.Voicemeeter.Client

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
