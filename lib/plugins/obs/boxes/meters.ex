defmodule TwitchService.Plugins.Obs.Boxes.Meters do
  @moduledoc "VU meters of the OBS inputs, with mute buttons."
  use TwitchToolsWeb.Box

  alias TwitchService.Plugins
  alias TwitchService.Plugins.Obs.{Box, Client}

  @impl TwitchToolsWeb.Box
  def box, do: %{id: "obs_meters", name: "OBS: audio meters"}

  @impl true
  def mount(_params, session, socket) do
    if connected?(socket) && session["connection"],
      do: Plugins.subscribe_stream(session["connection"], "meters")

    {:ok, Box.mount(assign(socket, levels: [], muted: %{}), __MODULE__, session, nil)}
  end

  # mute states are asked once per input, then kept up to date by events
  def fetch(_client, _assigns), do: [muted: %{}]

  @impl true
  def handle_info({:plugin_stream, "meters", levels}, socket) do
    socket = Enum.reduce(levels, socket, fn {input, _}, socket -> know_mute(socket, input) end)
    {:noreply, assign(socket, levels: levels, online: true)}
  end

  def handle_info({:plugin_event, name, "InputMuteStateChanged", data}, %{assigns: %{name: name}} = socket) do
    muted = Map.put(socket.assigns.muted, data["inputName"], data["inputMuted"])
    {:noreply, assign(socket, muted: muted)}
  end

  def handle_info(:plugins_changed, socket),
    do: {:noreply, Box.load(assign(socket, levels: []), __MODULE__)}

  def handle_info(_other, socket), do: {:noreply, socket}

  defp know_mute(socket, input) do
    with false <- Map.has_key?(socket.assigns.muted, input),
         {:ok, client} <- Box.client(socket) do
      muted = Box.get(client, "GetInputMute", %{inputName: input})["inputMuted"] == true
      assign(socket, muted: Map.put(socket.assigns.muted, input, muted))
    else
      _ -> socket
    end
  end

  @impl true
  def handle_event("mute", %{"input" => input}, socket) do
    with {:ok, client} <- Box.client(socket),
         do: Client.request(client, "ToggleInputMute", %{inputName: input})

    {:noreply, socket}
  end

  # -60 dB to 0 dB across the bar
  defp width(mul) when mul > 0, do: max(0, min(100, (20 * :math.log10(mul) + 60) / 60 * 100))
  defp width(_), do: 0

  @impl true
  def render(assigns) do
    ~H"""
    <p :if={!@online} class="p-2 text-sm opacity-60">OBS is not connected.</p>
    <p :if={@online && @levels == []} class="p-2 text-sm opacity-60">No active audio input.</p>
    <ul :if={@online} class="h-full overflow-y-auto p-2 space-y-2 text-sm">
      <li :for={{input, level} <- @levels} class="flex items-center gap-2">
        <span class="w-32 truncate">{input}</span>
        <div class="flex-1 h-3 rounded bg-base-300 overflow-hidden">
          <div
            class={["h-full", if(width(level) > 85, do: "bg-error", else: "bg-success")]}
            style={"width:#{Float.round(width(level) / 1, 1)}%"}
          >
          </div>
        </div>
        <button
          class={["btn btn-xs w-16", @muted[input] && "btn-error"]}
          phx-click="mute"
          phx-value-input={input}
        >
          {if @muted[input], do: "Muted", else: "Mute"}
        </button>
      </li>
    </ul>
    """
  end
end
