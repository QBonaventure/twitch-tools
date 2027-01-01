defmodule TwitchToolsWeb.Boxes.Chat do
  @moduledoc "Recent chat, newest at the bottom."
  use TwitchToolsWeb.Box

  alias TwitchService.Chat.{Live, Store}

  @keep 100

  @impl TwitchToolsWeb.Box
  def box, do: %{id: "chat", name: "Chat"}

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket), do: Live.subscribe()
    {:ok, assign(socket, messages: Store.list_recent(limit: @keep))}
  end

  @impl true
  def handle_info({:chat_message, message}, socket) do
    {:noreply, assign(socket, messages: Enum.take(socket.assigns.messages ++ [message], -@keep))}
  end

  def handle_info(_other, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    ~H"""
    <!-- reversed column: stays scrolled to the newest message -->
    <div class="h-full overflow-y-auto flex flex-col-reverse p-2 text-sm">
      <p :if={@messages == []} class="opacity-60">No message yet.</p>
      <div>
        <p
          :for={m <- @messages}
          id={"message-#{m.id}"}
          class={["py-0.5 break-words", m.reward_id && "bg-primary/10"]}
        >
          <span :for={role <- roles(m)} class="badge badge-xs mr-1">{role}</span>
          <span class="font-semibold" style={color(m.color)}>{m.chatter_name}</span>: {m.text}
        </p>
      </div>
    </div>
    """
  end

  defp roles(message) do
    for %{"set_id" => id} <- message.badges || [], id in ~w(broadcaster moderator vip), do: id
  end

  defp color("#" <> hex = color) do
    if hex =~ ~r/^[0-9a-fA-F]{6}$/, do: "color: #{color}"
  end

  defp color(_), do: nil
end
