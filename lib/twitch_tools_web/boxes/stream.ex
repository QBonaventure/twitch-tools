defmodule TwitchToolsWeb.Boxes.Stream do
  @moduledoc """
  The channel as viewers see it, in Twitch's own player. It starts muted, so the
  stream's sound doesn't loop back into it.

  Twitch only allows the player on HTTPS pages and on localhost, and starts it
  by itself only when it is at least 400x300.
  """
  use TwitchToolsWeb.Box

  alias TwitchService.Channel

  @impl TwitchToolsWeb.Box
  def box, do: %{id: "twitch_stream", name: "Twitch: live stream"}

  @impl true
  def mount(_params, _session, socket) do
    socket = assign(socket, login: nil, error: false)
    {:ok, if(connected?(socket), do: find_channel(socket), else: socket)}
  end

  defp find_channel(socket) do
    socket
    |> assign(error: false)
    |> start_async(:login, &Channel.login/0)
  end

  @impl true
  def handle_async(:login, {:ok, {:ok, login}}, socket),
    do: {:noreply, assign(socket, login: login)}

  def handle_async(:login, _failed, socket), do: {:noreply, assign(socket, error: true)}

  @impl true
  def handle_event("retry", _params, socket), do: {:noreply, find_channel(socket)}

  @impl true
  def render(assigns) do
    ~H"""
    <div :if={@error} class="p-2 text-sm">
      <p class="opacity-60">Twitch didn't tell which channel to show.</p>
      <button class="btn btn-xs" phx-click="retry">Try again</button>
    </div>
    <%!-- while editing, the player must not catch the pointer of a divider being dragged --%>
    <div :if={@login} class={["h-full overflow-auto", @editing && "pointer-events-none"]}>
      <div
        id={"twitch-player-#{@socket.id}"}
        phx-hook=".Player"
        phx-update="ignore"
        data-channel={@login}
        class="h-full w-full min-w-[400px] min-h-[300px] flex flex-col bg-black"
      >
      </div>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Player">
      export default {
        mounted() {
          const {hostname, protocol} = window.location

          if (protocol !== "https:" && hostname !== "localhost") {
            const hint = document.createElement("p")
            hint.className = "p-2 text-sm text-white"
            hint.textContent = "Twitch only plays here on a localhost or HTTPS address."
            this.el.append(hint)
          }

          const player = document.createElement("iframe")
          const query = new URLSearchParams({
            channel: this.el.dataset.channel,
            parent: hostname,
            muted: "true",
          })
          player.src = `https://player.twitch.tv/?${query}`
          player.title = "Twitch live stream"
          player.allow = "autoplay; fullscreen"
          player.className = "w-full flex-1 border-0"
          this.el.append(player)
        },
      }
    </script>
    """
  end
end
