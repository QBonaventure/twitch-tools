defmodule TwitchToolsWeb.Boxes.Events do
  @moduledoc "Latest follows, subs, raids, cheers and rewards, newest first."
  use TwitchToolsWeb.Box

  alias TwitchService.Events

  @impl TwitchToolsWeb.Box
  def box, do: %{id: "events", name: "Events"}

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket), do: Events.subscribe()
    {:ok, assign(socket, events: Events.recent())}
  end

  @impl true
  def handle_info({:stream_event, event}, socket) do
    {:noreply, assign(socket, events: Enum.take([event | socket.assigns.events], 50))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <ul class="h-full overflow-y-auto p-2 text-sm divide-y divide-base-300">
      <li :if={@events == []} class="opacity-60">Nothing yet.</li>
      <li :for={e <- @events} id={"event-#{e.id}"} class="py-1 flex gap-2">
        <span class="badge badge-sm badge-outline">{e.kind}</span>
        <span><b>{e.user_name}</b> {e.detail}</span>
      </li>
    </ul>
    """
  end
end
