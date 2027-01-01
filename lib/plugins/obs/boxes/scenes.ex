defmodule TwitchService.Plugins.Obs.Boxes.Scenes do
  @moduledoc "One button per scene."
  use TwitchToolsWeb.Box

  alias TwitchService.Plugins.Obs.{Box, Client}

  @impl TwitchToolsWeb.Box
  def box, do: %{id: "obs_scenes", name: "OBS: scenes"}

  @impl true
  def mount(_params, session, socket),
    do: {:ok, Box.mount(assign(socket, scenes: [], current: nil), __MODULE__, session, nil)}

  def fetch(client, _assigns) do
    list = Box.get(client, "GetSceneList")

    [
      scenes: list |> Map.get("scenes", []) |> Enum.map(& &1["sceneName"]) |> Enum.reverse(),
      current: list["currentProgramSceneName"]
    ]
  end

  @impl true
  def handle_event("switch", %{"scene" => scene}, socket) do
    with {:ok, client} <- Box.client(socket),
         do: Client.request(client, "SetCurrentProgramScene", %{sceneName: scene})

    {:noreply, Box.load(socket, __MODULE__)}
  end

  @impl true
  def handle_info(:plugins_changed, socket), do: {:noreply, Box.load(socket, __MODULE__)}

  def handle_info({:plugin_event, name, event, _}, %{assigns: %{name: name}} = socket)
      when event in ["CurrentProgramSceneChanged", "SceneListChanged", "SceneNameChanged"],
      do: {:noreply, Box.load(socket, __MODULE__)}

  def handle_info(_other, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    ~H"""
    <p :if={!@online} class="p-2 text-sm opacity-60">OBS is not connected.</p>
    <div :if={@online} class="h-full overflow-y-auto p-2 grid gap-2 content-start grid-cols-[repeat(auto-fill,minmax(8rem,1fr))]">
      <button
        :for={scene <- @scenes}
        class={["btn", scene == @current && "btn-primary"]}
        phx-click="switch"
        phx-value-scene={scene}
      >
        {scene}
      </button>
    </div>
    """
  end
end
