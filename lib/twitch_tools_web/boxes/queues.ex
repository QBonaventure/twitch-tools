defmodule TwitchToolsWeb.Boxes.Queues do
  @moduledoc "What is running and coming up, with pause and skip."
  use TwitchToolsWeb.Box

  alias TwitchService.Queues

  @impl TwitchToolsWeb.Box
  def box, do: %{id: "queues", name: "Queues"}

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket), do: Queues.subscribe()
    {:ok, load(socket)}
  end

  defp load(socket), do: assign(socket, queues: Queues.snapshot().queues)

  @impl true
  def handle_info(:queues_changed, socket), do: {:noreply, load(socket)}

  @impl true
  def handle_event(event, %{"id" => id}, socket) do
    id = String.to_integer(id)

    case event do
      "pause" -> Queues.pause(id)
      "resume" -> Queues.resume(id)
      "skip" -> Queues.skip(id)
    end

    {:noreply, load(socket)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="h-full overflow-y-auto p-2 space-y-3 text-sm">
      <div :for={view <- @queues}>
        <div class="flex items-center gap-2">
          <b>{view.queue.name}</b>
          <span :if={view.queue.paused} class="badge badge-sm badge-warning">paused</span>
          <button
            class="btn btn-xs ml-auto"
            phx-click={if view.queue.paused, do: "resume", else: "pause"}
            phx-value-id={view.queue.id}
          >
            {if view.queue.paused, do: "Resume", else: "Pause"}
          </button>
        </div>
        <div :for={entry <- view.running} class="flex items-center gap-2 bg-primary/10 rounded p-1">
          <span class="loading loading-spinner loading-xs"></span>
          <span class="truncate">{Queues.title(entry)}</span>
          <button class="btn btn-xs ml-auto" phx-click="skip" phx-value-id={entry.id}>Skip</button>
        </div>
        <div :for={entry <- Enum.take(view.waiting, 5)} class="flex items-center gap-2 pl-5">
          <span class="truncate opacity-70">{Queues.title(entry)}</span>
          <button class="btn btn-xs btn-ghost ml-auto" phx-click="skip" phx-value-id={entry.id}>
            Remove
          </button>
        </div>
        <p :if={length(view.waiting) > 5} class="pl-5 opacity-60">
          and {length(view.waiting) - 5} more
        </p>
      </div>
    </div>
    """
  end
end
