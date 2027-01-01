defmodule TwitchService.Plugins.Obs do
  @moduledoc """
  Drives OBS Studio (28 or later) through its built-in WebSocket server:
  in OBS, Tools > WebSocket Server Settings. One connection per OBS.
  """
  @behaviour TwitchService.Plugins.Plugin

  alias TwitchService.Plugins.Obs.Client

  @impl true
  def id, do: "obs"

  @impl true
  def name, do: "OBS Studio"

  @impl true
  def config_fields do
    [
      %{
        key: "host",
        label: "Host",
        type: :text,
        default: "localhost",
        help: "From WSL, if localhost fails, use the Windows IP given by: ip route show default"
      },
      %{key: "port", label: "Port", type: :number, default: 4455},
      %{key: "password", label: "Password", type: :password}
    ]
  end

  @impl true
  def actions do
    [
      %{id: "switch_scene", label: "Switch scene", fields: [choice("scene", "Scene")]},
      %{
        id: "set_source",
        label: "Show or hide a source",
        fields: [choice("scene", "Scene"), choice("source", "Source"), toggle("visible", "Visible")]
      },
      %{
        id: "set_filter",
        label: "Turn a filter on or off",
        fields: [
          choice("source", "Source or scene"),
          choice("filter", "Filter"),
          toggle("enabled", "Enabled")
        ]
      },
      %{
        id: "set_mute",
        label: "Mute or unmute an input",
        fields: [choice("input", "Input"), toggle("muted", "Muted")]
      }
    ]
  end

  defp choice(key, label), do: %{key: key, label: label, type: :choice}
  defp toggle(key, label), do: %{key: key, label: label, type: :boolean}

  @impl true
  def start_client(config, owner), do: Client.start_link(config, owner)

  @impl true
  def boxes do
    alias TwitchService.Plugins.Obs.Boxes.{Meters, Preview, Scenes, Status}
    [Scenes, Meters, Preview, Status]
  end

  @impl true
  def perform(client, "switch_scene", %{"scene" => scene}) do
    with {:ok, %{"currentProgramSceneName" => previous}} <-
           Client.request(client, "GetCurrentProgramScene"),
         {:ok, _} <- Client.request(client, "SetCurrentProgramScene", %{sceneName: scene}) do
      {:ok, {"switch_scene", %{"scene" => previous}}}
    end
  end

  def perform(client, "set_source", %{"scene" => scene, "source" => source, "visible" => visible} = p) do
    with {:ok, %{"sceneItemId" => item}} <-
           Client.request(client, "GetSceneItemId", %{sceneName: scene, sourceName: source}),
         target = %{sceneName: scene, sceneItemId: item},
         {:ok, %{"sceneItemEnabled" => previous}} <-
           Client.request(client, "GetSceneItemEnabled", target),
         {:ok, _} <-
           Client.request(client, "SetSceneItemEnabled", Map.put(target, :sceneItemEnabled, visible)) do
      {:ok, {"set_source", %{p | "visible" => previous}}}
    end
  end

  def perform(client, "set_filter", %{"source" => source, "filter" => filter, "enabled" => on} = p) do
    target = %{sourceName: source, filterName: filter}

    with {:ok, %{"filterEnabled" => previous}} <- Client.request(client, "GetSourceFilter", target),
         {:ok, _} <-
           Client.request(client, "SetSourceFilterEnabled", Map.put(target, :filterEnabled, on)) do
      {:ok, {"set_filter", %{p | "enabled" => previous}}}
    end
  end

  def perform(client, "set_mute", %{"input" => input, "muted" => muted} = p) do
    with {:ok, %{"inputMuted" => previous}} <-
           Client.request(client, "GetInputMute", %{inputName: input}),
         {:ok, _} <- Client.request(client, "SetInputMute", %{inputName: input, inputMuted: muted}) do
      {:ok, {"set_mute", %{p | "muted" => previous}}}
    end
  end

  def perform(_client, _action, _params), do: {:error, "unknown action or missing values"}

  @impl true
  def options(client, "switch_scene", _params), do: %{"scene" => scenes(client)}

  def options(client, "set_source", params) do
    sources =
      case params["scene"] do
        scene when scene in [nil, ""] -> []
        scene -> names(client, "GetSceneItemList", %{sceneName: scene}, "sceneItems", "sourceName")
      end

    %{"scene" => scenes(client), "source" => sources}
  end

  def options(client, "set_filter", params) do
    filters =
      case params["source"] do
        source when source in [nil, ""] ->
          []

        source ->
          names(client, "GetSourceFilterList", %{sourceName: source}, "filters", "filterName")
      end

    %{"source" => inputs(client) ++ scenes(client), "filter" => filters}
  end

  def options(client, "set_mute", _params), do: %{"input" => inputs(client)}
  def options(_client, _action, _params), do: %{}

  # OBS lists scenes bottom first
  defp scenes(client),
    do: client |> names("GetSceneList", %{}, "scenes", "sceneName") |> Enum.reverse()

  defp inputs(client), do: names(client, "GetInputList", %{}, "inputs", "inputName")

  defp names(client, request, data, list, key) do
    case Client.request(client, request, data) do
      {:ok, %{^list => entries}} -> Enum.map(entries, & &1[key])
      _ -> []
    end
  end
end
