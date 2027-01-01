defmodule TwitchService.Plugins.Obs.Boxes.Preview do
  @moduledoc "A picture of the program scene, refreshed every second."
  use TwitchToolsWeb.Box

  alias TwitchService.Plugins.Obs.Box

  @impl TwitchToolsWeb.Box
  def box, do: %{id: "obs_preview", name: "OBS: video feedback"}

  @impl true
  def mount(_params, session, socket) do
    every = if connected?(socket), do: 1_000
    {:ok, Box.mount(assign(socket, image: nil), __MODULE__, session, every)}
  end

  def fetch(client, _assigns) do
    scene = Box.get(client, "GetCurrentProgramScene")["currentProgramSceneName"]

    shot =
      scene &&
        Box.get(client, "GetSourceScreenshot", %{
          sourceName: scene,
          imageFormat: "jpg",
          imageWidth: 640,
          imageCompressionQuality: 60
        })

    [image: shot && shot["imageData"]]
  end

  @impl true
  def handle_info(message, socket) when message in [:tick, :plugins_changed],
    do: {:noreply, Box.load(socket, __MODULE__)}

  def handle_info(_other, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    ~H"""
    <p :if={!@online} class="p-2 text-sm opacity-60">OBS is not connected.</p>
    <img :if={@online && @image} src={@image} alt="Program" class="h-full w-full object-contain bg-black" />
    """
  end
end
