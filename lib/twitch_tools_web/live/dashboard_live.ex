defmodule TwitchToolsWeb.DashboardLive do
  @moduledoc """
  The dashboard used while streaming: a split screen of boxes. It opens locked;
  "Edit layout" allows splitting, resizing and choosing boxes.
  """
  use TwitchToolsWeb, :live_view

  alias TwitchService.{Dashboard, Plugins, Queues}
  alias TwitchService.Dashboard.Layout
  alias Phoenix.LiveView.ColocatedHook

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Queues.subscribe()
      Plugins.subscribe()
      :timer.send_interval(5_000, :refresh)
    end

    {:ok,
     socket
     |> assign(page_title: "Live", editing: false, tree: Dashboard.load(), boxes: Dashboard.boxes())
     # tells this page's boxes when the layout is locked or unlocked
     |> assign(topic: "dashboard:#{System.unique_integer([:positive])}")
     |> load_status()}
  end

  defp load_status(socket) do
    assign(socket,
      live: stream_live?(),
      paused_all: Queues.snapshot().paused_all,
      connections: Plugins.list()
    )
  end

  # the process is not started when games are turned off
  defp stream_live? do
    Process.whereis(TwitchService.Games.Stream) && TwitchService.Games.Stream.live?()
  end

  @impl true
  def handle_info(message, socket) when message in [:refresh, :queues_changed, :plugins_changed],
    do: {:noreply, load_status(socket)}

  def handle_info(_event, socket), do: {:noreply, socket}

  @impl true
  def handle_event("toggle_edit", _, socket) do
    editing = not socket.assigns.editing

    Phoenix.PubSub.broadcast(
      TwitchTools.PubSub,
      socket.assigns.topic,
      {:dashboard_editing, editing}
    )

    {:noreply, assign(socket, editing: editing)}
  end

  def handle_event("pause_all", _, socket) do
    if socket.assigns.paused_all, do: Queues.resume_all(), else: Queues.pause_all()
    {:noreply, load_status(socket)}
  end

  # everything below changes the layout: refused while locked
  def handle_event(_event, _params, %{assigns: %{editing: false}} = socket),
    do: {:noreply, socket}

  def handle_event("split", %{"pane" => pane, "dir" => dir}, socket),
    do: change(socket, &Layout.split(&1, int(pane), dir))

  def handle_event("close", %{"pane" => pane}, socket),
    do: change(socket, &Layout.close(&1, int(pane)))

  def handle_event("resize", %{"split" => id, "ratio" => ratio}, socket) when is_number(ratio),
    do: change(socket, &Layout.resize(&1, int(id), ratio / 1))

  def handle_event("choose", %{"pane" => pane} = params, socket) do
    box = Enum.find(socket.assigns.boxes, &(&1.id == params["box"]))

    connection =
      box && box.plugin &&
        pick_connection(socket.assigns.connections, box.plugin, params["connection"])

    change(socket, &Layout.put(&1, int(pane), %{"box" => box && box.id, "connection" => connection}))
  end

  # the chosen connection if it suits the box, else the first that does
  defp pick_connection(connections, plugin, chosen) do
    suited = for c <- connections, c.plugin == plugin, do: c.id
    Enum.find(suited, &(to_string(&1) == chosen)) || List.first(suited)
  end

  defp change(socket, fun) do
    tree = fun.(socket.assigns.tree)
    Dashboard.save(tree)
    {:noreply, assign(socket, tree: tree)}
  end

  defp int(value) when is_integer(value), do: value
  defp int(value), do: String.to_integer(value)

  defp style({x, y, w, h}), do: "left:#{x}%;top:#{y}%;width:#{w}%;height:#{h}%"

  defp divider_style(%{"dir" => "row", "ratio" => r}, {x, y, w, h}),
    do: "left:calc(#{x + w * r}% - 4px);top:#{y}%;width:8px;height:#{h}%"

  defp divider_style(%{"ratio" => r}, {x, y, w, h}),
    do: "top:calc(#{y + h * r}% - 4px);left:#{x}%;height:8px;width:#{w}%"

  @impl true
  def render(assigns) do
    {panes, dividers} = Layout.rects(assigns.tree)
    assigns = assign(assigns, panes: panes, dividers: dividers)

    ~H"""
    <div class="h-screen flex flex-col">
      <header class="flex flex-wrap items-center gap-2 px-3 py-1 border-b border-base-300">
        <span class={["badge", if(@live, do: "badge-error", else: "badge-ghost")]}>
          {cond do
            @live -> "LIVE"
            @live == false -> "offline"
            true -> "stream status unknown"
          end}
        </span>
        <span
          :for={c <- @connections}
          :if={c.enabled}
          class={["badge badge-outline", if(c.status == :connected, do: "badge-success", else: "badge-error")]}
        >
          {c.name}
        </span>
        <div class="ml-auto flex gap-2">
          <button
            id="pause-all"
            class={["btn btn-sm", if(@paused_all, do: "btn-success", else: "btn-warning")]}
            phx-click="pause_all"
          >
            {if @paused_all, do: "Resume all", else: "Pause all"}
          </button>
          <button id="toggle-edit" class="btn btn-sm" phx-click="toggle_edit">
            <.icon
              name={if @editing, do: "hero-lock-open", else: "hero-lock-closed"}
              class="size-4"
            />
            {if @editing, do: "Lock layout", else: "Edit layout"}
          </button>
          <.link href={~p"/dashboard"} class="btn btn-sm btn-ghost">Settings</.link>
        </div>
      </header>

      <main id="canvas" class="relative flex-1 min-h-0">
        <section
          :for={{pane, rect} <- @panes}
          id={"pane-#{pane["id"]}"}
          class="absolute p-0.5"
          style={style(rect)}
        >
          <div class="h-full flex flex-col rounded border border-base-300 overflow-hidden">
            <.pane pane={pane} boxes={@boxes} connections={@connections} editing={@editing} topic={@topic} socket={@socket} />
          </div>
        </section>

        <div
          :for={{node, {x, y, w, h} = rect} <- @dividers}
          :if={@editing}
          id={"divider-#{node["id"]}"}
          phx-hook=".Divider"
          data-split={node["id"]}
          data-dir={node["dir"]}
          data-x={x}
          data-y={y}
          data-w={w}
          data-h={h}
          class={[
            "absolute z-10 bg-primary/30 hover:bg-primary touch-none",
            if(node["dir"] == "row", do: "cursor-col-resize", else: "cursor-row-resize")
          ]}
          style={divider_style(node, rect)}
        >
        </div>
      </main>
    </div>

    <script :type={ColocatedHook} name=".Divider">
      export default {
        mounted() {
          let dragging = false, last = 0
          const send = (e, force) => {
            if (!force && Date.now() - last < 40) return
            last = Date.now()
            const d = this.el.dataset
            const canvas = this.el.parentElement.getBoundingClientRect()
            const row = d.dir === "row"
            const at = row
              ? (e.clientX - canvas.left) / canvas.width * 100
              : (e.clientY - canvas.top) / canvas.height * 100
            const ratio = (at - Number(row ? d.x : d.y)) / Number(row ? d.w : d.h)
            this.pushEvent("resize", {split: Number(d.split), ratio})
          }
          this.el.addEventListener("pointerdown", e => {
            e.preventDefault()
            dragging = true
            this.el.setPointerCapture(e.pointerId)
          })
          this.el.addEventListener("pointermove", e => dragging && send(e))
          this.el.addEventListener("pointerup", e => {
            if (dragging) send(e, true)
            dragging = false
          })
        }
      }
    </script>
    """
  end

  attr :pane, :map, required: true
  attr :boxes, :list, required: true
  attr :connections, :list, required: true
  attr :editing, :boolean, required: true
  attr :topic, :string, required: true
  attr :socket, Phoenix.LiveView.Socket, required: true

  defp pane(assigns) do
    box = Enum.find(assigns.boxes, &(&1.id == assigns.pane["box"]))

    suited =
      if box && box.plugin, do: Enum.filter(assigns.connections, &(&1.plugin == box.plugin)), else: []

    assigns = assign(assigns, box: box, suited: suited)

    ~H"""
    <%!-- One header and one body, always there: locking must not move the box,
         since a moved iframe (the Twitch player) loads again. --%>
    <div id={"head-#{@pane["id"]}"}>
      <div :if={@editing} class="flex flex-wrap items-center gap-1 bg-base-200 p-1">
        <form id={"choose-#{@pane["id"]}"} phx-change="choose" class="flex gap-1">
          <input type="hidden" name="pane" value={@pane["id"]} />
          <select name="box" class="select select-xs w-40">
            <option value="">Empty</option>
            {Phoenix.HTML.Form.options_for_select(Enum.map(@boxes, &{&1.name, &1.id}), @pane["box"])}
          </select>
          <select :if={@suited != []} name="connection" class="select select-xs w-32">
            {Phoenix.HTML.Form.options_for_select(
              Enum.map(@suited, &{&1.name, &1.id}),
              @pane["connection"]
            )}
          </select>
        </form>
        <div class="ml-auto flex gap-1">
          <button
            class="btn btn-xs"
            phx-click="split"
            phx-value-pane={@pane["id"]}
            phx-value-dir="row"
            title="Split to the right"
          >
            ◫
          </button>
          <button
            class="btn btn-xs"
            phx-click="split"
            phx-value-pane={@pane["id"]}
            phx-value-dir="col"
            title="Split below"
          >
            ⊟
          </button>
          <button class="btn btn-xs" phx-click="close" phx-value-pane={@pane["id"]} title="Close">
            ✕
          </button>
        </div>
      </div>
      <div :if={!@editing && @box} class="px-2 text-xs font-semibold uppercase opacity-50">
        {@box.name}
      </div>
    </div>
    <div id={"body-#{@pane["id"]}"} class="flex-1 min-h-0">
      <%= cond do %>
        <% @box -> %>
          {live_render(@socket, @box.module,
            id: "box-#{@pane["id"]}-#{@box.id}-#{@pane["connection"]}",
            session: %{
              "connection" => @pane["connection"],
              "editing" => @editing,
              "dashboard" => @topic
            },
            container: {:div, class: "h-full"}
          )}
        <% @pane["box"] -> %>
          <p class="p-2 text-sm opacity-60">This box's plugin is not installed.</p>
        <% true -> %>
          <p class="p-2 text-sm opacity-60">
            {if @editing, do: "Choose a box above.", else: "Empty"}
          </p>
      <% end %>
    </div>
    """
  end
end
