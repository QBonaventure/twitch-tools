defmodule TwitchService.Plugins.Obs.Boxes.Status do
  @moduledoc "Streaming and recording state, frames dropped, CPU."
  use TwitchToolsWeb.Box

  alias TwitchService.Plugins.Obs.Box

  @impl TwitchToolsWeb.Box
  def box, do: %{id: "obs_status", name: "OBS: stream health"}

  @impl true
  def mount(_params, session, socket) do
    every = if connected?(socket), do: 2_000
    {:ok, Box.mount(assign(socket, stream: %{}, record: %{}, stats: %{}), __MODULE__, session, every)}
  end

  def fetch(client, _assigns) do
    [
      stream: Box.get(client, "GetStreamStatus"),
      record: Box.get(client, "GetRecordStatus"),
      stats: Box.get(client, "GetStats")
    ]
  end

  @impl true
  def handle_info(message, socket) when message in [:tick, :plugins_changed],
    do: {:noreply, Box.load(socket, __MODULE__)}

  def handle_info(_other, socket), do: {:noreply, socket}

  defp timecode(%{"outputActive" => true, "outputTimecode" => time}),
    do: time |> String.split(".") |> hd()

  defp timecode(_), do: "off"

  defp round1(number) when is_number(number), do: Float.round(number / 1, 1)
  defp round1(_), do: "-"

  @impl true
  def render(assigns) do
    ~H"""
    <p :if={!@online} class="p-2 text-sm opacity-60">OBS is not connected.</p>
    <dl :if={@online} class="h-full overflow-y-auto p-2 grid grid-cols-2 gap-x-3 content-start text-sm">
      <dt class="opacity-60">Streaming</dt>
      <dd>{timecode(@stream)}</dd>
      <dt class="opacity-60">Recording</dt>
      <dd>{timecode(@record)}</dd>
      <dt class="opacity-60">Frames dropped (network)</dt>
      <dd>{@stream["outputSkippedFrames"] || 0} / {@stream["outputTotalFrames"] || 0}</dd>
      <dt class="opacity-60">FPS</dt>
      <dd>{round1(@stats["activeFps"])}</dd>
      <dt class="opacity-60">CPU %</dt>
      <dd>{round1(@stats["cpuUsage"])}</dd>
    </dl>
    """
  end
end
