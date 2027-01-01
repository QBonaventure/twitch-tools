defmodule TwitchService.Plugins.Obs.Boxes.Meters do
  @moduledoc """
  Vertical VU meters of the OBS inputs, looking like OBS's, with mute buttons.
  In edit mode they can be put in order, hidden, and given their own orange and
  red limits, one setting per connection for all scenes.

  Levels are pushed to the browser, which animates them: a page is only rendered
  again when inputs or settings change.
  """
  use TwitchToolsWeb.Box

  alias TwitchService.Dashboard.{BoxSettings, Order}
  alias TwitchService.Plugins
  alias TwitchService.Plugins.Obs.{Box, Client}

  # bottom of the meters, in dB
  @floor -60
  # where orange and red begin unless set otherwise, typed as positive numbers
  @defaults %{"orange" => 20, "red" => 10}

  @impl TwitchToolsWeb.Box
  def box, do: %{id: "obs_meters", name: "OBS: audio meters"}

  @impl true
  def mount(_params, session, socket) do
    if connected?(socket) && session["connection"],
      do: Plugins.subscribe_stream(session["connection"], "meters")

    settings = BoxSettings.get(key(session["connection"]))

    socket =
      assign(socket,
        inputs: [],
        muted: %{},
        order: settings["order"] || [],
        hidden: settings["hidden"] || [],
        colors: settings["colors"] || %{}
      )

    {:ok, Box.mount(socket, __MODULE__, session, nil)}
  end

  defp key(connection), do: "obs_meters:#{connection}"

  # mute states are asked once per input, then kept up to date by events
  def fetch(_client, _assigns), do: [muted: %{}]

  @impl true
  def handle_info({:plugin_stream, "meters", levels}, socket) do
    socket = Enum.reduce(levels, socket, fn {input, _}, socket -> know_mute(socket, input) end)
    {inputs, decibels} = read(levels, Map.new(socket.assigns.inputs))

    {:noreply,
     socket
     |> assign(inputs: sort(inputs, socket.assigns.order), online: true)
     |> push_event("meters:#{socket.id}", %{levels: decibels})}
  end

  def handle_info({:plugin_event, name, "InputMuteStateChanged", data}, %{assigns: %{name: name}} = socket) do
    muted = Map.put(socket.assigns.muted, data["inputName"], data["inputMuted"])
    {:noreply, assign(socket, muted: muted)}
  end

  def handle_info(:plugins_changed, socket),
    do: {:noreply, Box.load(assign(socket, inputs: []), __MODULE__)}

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

  @doc """
  From the peaks of OBS: the inputs with their number of bars, and the level of
  each bar in dB. `known` is the number of bars each input had until now.

  OBS gives mono sources as two identical channels, so an input gets two bars
  once its channels differ, and keeps them so that it doesn't flicker.
  """
  def read(levels, known) do
    levels
    |> Enum.map(fn {input, peaks} ->
      bars =
        case peaks do
          [left, right | _] when left != right -> 2
          _ -> Map.get(known, input, 1)
        end

      shown =
        case {bars, peaks} do
          {1, _} -> [Enum.max(peaks, fn -> 0 end)]
          {2, [left, right | _]} -> [left, right]
          {2, _} -> [0, 0]
        end

      {{input, bars}, {input, Enum.map(shown, &decibels/1)}}
    end)
    |> Enum.unzip()
    |> then(fn {inputs, decibels} -> {inputs, Map.new(decibels)} end)
  end

  defp decibels(mul) when mul > 0, do: Float.round(max(@floor, min(0, 20 * :math.log10(mul))) / 1, 1)
  defp decibels(_), do: @floor / 1

  defp sort(inputs, order) do
    by_name = Map.new(inputs)
    for name <- Order.sort(Map.keys(by_name), order), do: {name, by_name[name]}
  end

  @impl true
  def handle_event("move", %{"input" => input, "step" => step}, %{assigns: %{editing: true}} = socket)
      when step in ["-1", "1"] do
    visible = Enum.map(socket.assigns.inputs, &elem(&1, 0))
    order = Order.move(socket.assigns.order, visible, input, String.to_integer(step))
    socket = assign(socket, order: order, inputs: sort(socket.assigns.inputs, order))
    {:noreply, save(socket)}
  end

  def handle_event("move", _params, socket), do: {:noreply, socket}

  # hides a meter, or brings it back
  def handle_event("toggle_hidden", %{"input" => input}, %{assigns: %{editing: true}} = socket) do
    hidden = socket.assigns.hidden
    hidden = if input in hidden, do: List.delete(hidden, input), else: [input | hidden]
    {:noreply, save(assign(socket, hidden: hidden))}
  end

  def handle_event("toggle_hidden", _params, socket), do: {:noreply, socket}

  def handle_event("colors", %{"input" => input} = typed, %{assigns: %{editing: true}} = socket) do
    colors =
      case limits(typed) do
        empty when empty == %{} -> Map.delete(socket.assigns.colors, input)
        limits -> Map.put(socket.assigns.colors, input, limits)
      end

    {:noreply, save(assign(socket, colors: colors))}
  end

  def handle_event("colors", _params, socket), do: {:noreply, socket}

  def handle_event("mute", %{"input" => input}, socket) do
    with {:ok, client} <- Box.client(socket),
         do: Client.request(client, "ToggleInputMute", %{inputName: input})

    {:noreply, socket}
  end

  defp save(%{assigns: assigns} = socket) do
    BoxSettings.put(key(assigns.id), %{
      "order" => assigns.order,
      "hidden" => assigns.hidden,
      "colors" => assigns.colors
    })

    socket
  end

  @doc """
  The limits set on one meter, from what was typed: only the digits count, and
  a limit left empty goes back to its default.
  """
  def limits(typed) do
    for {name, _default} <- @defaults,
        digits = String.replace(typed[name] || "", ~r/\D/, ""),
        digits != "",
        into: %{},
        do: {name, min(String.to_integer(digits), -@floor)}
  end

  # where the zones of one meter begin, in dB. Orange never starts above red.
  defp zone_starts(colors, input) do
    %{"orange" => orange, "red" => red} = Map.merge(@defaults, Map.get(colors, input, %{}))
    {-max(orange, red), -red}
  end

  # hidden meters stay visible (dimmed) while editing, to be brought back
  defp shown(inputs, _hidden, true), do: inputs
  defp shown(inputs, hidden, false), do: Enum.reject(inputs, fn {input, _} -> input in hidden end)

  # height of a level along the meter, in %
  defp percent(db), do: Float.round((db - @floor) / -@floor * 100, 2)

  defp zones({orange_at, red_at}, green, orange, red) do
    "background:linear-gradient(to top," <>
      "#{green} #{percent(orange_at)}%,#{orange} #{percent(orange_at)}% #{percent(red_at)}%," <>
      "#{red} #{percent(red_at)}%)"
  end

  defp track(starts), do: zones(starts, "#1f5c2a", "#6e4610", "#6e1f1f")
  defp level(starts), do: zones(starts, "#3ddc55", "#ff9a1f", "#ff3b3b")

  # a column of the same shape as a meter, so that the marks line up with the bars
  defp scale(assigns) do
    assigns = assign(assigns, marks: Enum.to_list(0..@floor//-6))

    ~H"""
    <li
      class={[
        "sticky z-10 w-7 shrink-0 flex flex-col gap-1 bg-base-100",
        if(@side == :left, do: "left-0 pl-2", else: "right-0 pr-2")
      ]}
      aria-hidden="true"
    >
      <div class="flex-1 min-h-40 flex flex-col py-1.5">
        <div class="relative flex-1 text-[10px] leading-none text-base-content/60 tabular-nums">
          <span
            :for={db <- @marks}
            class={["absolute translate-y-1/2", if(@side == :left, do: "right-0", else: "left-0")]}
            style={"bottom:#{percent(db)}%"}
          >
            {db}
          </span>
        </div>
      </div>
      <%!-- the room a meter takes for its name and buttons --%>
      <div class="h-24 shrink-0"></div>
      <span class="btn btn-xs invisible"></span>
      <div :if={@editing} class="flex"><span class="btn btn-xs invisible w-0 p-0"></span></div>
      <span :if={@editing} class="btn btn-xs invisible"></span>
      <div :if={@editing} class="flex flex-col gap-1 invisible">
        <span class="input input-xs w-0 p-0 border-0"></span>
        <span class="input input-xs w-0 p-0 border-0"></span>
      </div>
    </li>
    """
  end

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        shown: shown(assigns.inputs, assigns.hidden, assigns.editing),
        floor: @floor,
        defaults: @defaults
      )

    ~H"""
    <p :if={!@online} class="p-2 text-sm opacity-60">OBS is not connected.</p>
    <p :if={@online && @inputs == []} class="p-2 text-sm opacity-60">No active audio input.</p>
    <p :if={@online && @inputs != [] && @shown == []} class="p-2 text-sm opacity-60">
      All meters are hidden. Unlock the layout to show them again.
    </p>
    <ul
      :if={@online}
      id={"meters-#{@socket.id}"}
      phx-hook=".Meters"
      data-event={"meters:#{@socket.id}"}
      data-floor={@floor}
      class="h-full flex gap-1 overflow-auto py-2 text-xs"
    >
      <.scale :if={@shown != []} side={:left} editing={@editing} />
      <li
        :for={{input, bars} <- @shown}
        class={[
          "shrink-0 flex flex-col items-center gap-1",
          if(@editing, do: "w-12", else: "w-4")
        ]}
      >
        <div class={["flex-1 min-h-40 flex py-1.5", input in @hidden && "opacity-30"]}>
          <%!-- the browser owns the inside of the bars --%>
          <% {orange_at, red_at} = starts = zone_starts(@colors, input) %>
          <div
            id={"bars-#{@socket.id}-#{:erlang.phash2(input)}-#{bars}#{orange_at}#{red_at}"}
            phx-update="ignore"
            class="flex gap-px"
          >
            <div
              :for={channel <- 0..(bars - 1)}
              data-input={input}
              data-channel={channel}
              data-orange={orange_at}
              data-red={red_at}
              class={["relative h-full overflow-hidden", if(bars == 2, do: "w-2", else: "w-3")]}
              style={track(starts)}
            >
              <div data-level class="absolute inset-0" style={level(starts) <> ";clip-path:inset(100% 0 0 0)"}>
              </div>
              <div data-tick class="absolute inset-x-0 h-0.5 hidden"></div>
            </div>
          </div>
        </div>
        <span
          class={[
            "h-24 shrink-0 overflow-hidden whitespace-nowrap [writing-mode:vertical-rl]",
            input in @hidden && "opacity-40 line-through"
          ]}
          title={input}
        >
          {input}
        </span>
        <button
          class={["btn btn-xs w-5 px-0", @muted[input] && "btn-error"]}
          phx-click="mute"
          phx-value-input={input}
          title={"#{if @muted[input], do: "Unmute", else: "Mute"} #{input}"}
          aria-label={"#{if @muted[input], do: "Unmute", else: "Mute"} #{input}"}
          aria-pressed={to_string(@muted[input] == true)}
        >
          M
        </button>
        <div :if={@editing} class="flex">
          <button
            :for={{step, arrow, label} <- [{-1, "←", "left"}, {1, "→", "right"}]}
            class="btn btn-xs w-6 px-0"
            phx-click="move"
            phx-value-input={input}
            phx-value-step={step}
            aria-label={"Move #{input} #{label}"}
          >
            {arrow}
          </button>
        </div>
        <button
          :if={@editing}
          class="btn btn-xs w-12 px-0"
          phx-click="toggle_hidden"
          phx-value-input={input}
          aria-label={"#{if input in @hidden, do: "Show", else: "Hide"} #{input}"}
        >
          {if input in @hidden, do: "Show", else: "Hide"}
        </button>
        <form
          :if={@editing}
          id={"colors-#{@socket.id}-#{:erlang.phash2(input)}"}
          class="flex flex-col gap-1"
          phx-change="colors"
          phx-submit="colors"
        >
          <input type="hidden" name="input" value={input} />
          <input
            :for={
              {name, label, border} <- [
                {"red", "Red", "input-error"},
                {"orange", "Orange", "input-warning"}
              ]
            }
            type="text"
            inputmode="numeric"
            name={name}
            value={get_in(@colors, [input, name])}
            placeholder={@defaults[name]}
            maxlength="3"
            class={["input input-xs w-12 px-1 text-center", border]}
            phx-debounce="600"
            title={"#{label} from (dB, without the minus): #{input}"}
            aria-label={"#{label} limit of #{input}"}
          />
        </form>
      </li>
      <.scale :if={@shown != []} side={:right} editing={@editing} />
    </ul>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Meters">
      // like OBS: the level rises at once and falls at its "fast" speed, the
      // peak tick holds, then comes down slowly until the level pushes it again
      const FALL = 23.53 // dB per second
      const HOLD = 2000 // ms
      const TICK_FALL = 12 // dB per second
      const STALE = 500 // ms without news means silence

      export default {
        mounted() {
          this.floor = Number(this.el.dataset.floor)
          this.state = new Map()
          this.levels = {}
          this.received = 0

          this.handleEvent(this.el.dataset.event, ({levels}) => {
            this.levels = levels
            this.received = performance.now()
          })

          let last = performance.now()
          const frame = (now) => {
            this.draw(now, Math.max(0, now - last) / 1000)
            last = now
            this.frame = requestAnimationFrame(frame)
          }
          this.frame = requestAnimationFrame(frame)
        },

        destroyed() { cancelAnimationFrame(this.frame) },

        draw(now, elapsed) {
          const silent = now - this.received > STALE

          for (const bar of this.el.querySelectorAll("[data-input]")) {
            const {input, channel} = bar.dataset
            const key = JSON.stringify([input, channel])
            const target = silent ? this.floor : this.levels[input]?.[channel] ?? this.floor
            const s = this.state.get(key) || {level: this.floor, tick: this.floor, at: 0}

            s.level = Math.max(target, s.level - FALL * elapsed)
            if (target >= s.tick) {
              s.tick = target
              s.at = now
            } else if (now - s.at > HOLD) {
              s.tick = Math.max(s.level, s.tick - TICK_FALL * elapsed)
            }
            this.state.set(key, s)

            bar.querySelector("[data-level]").style.clipPath =
              `inset(${100 - this.percent(s.level)}% 0 0 0)`

            const tick = bar.querySelector("[data-tick]")
            tick.classList.toggle("hidden", s.tick <= this.floor)
            tick.style.bottom = `calc(${this.percent(s.tick)}% - 2px)`
            tick.style.background =
              s.tick >= Number(bar.dataset.red) ? "#ff8080" :
              s.tick >= Number(bar.dataset.orange) ? "#ffc266" : "#8dff9d"
          }
        },

        percent(db) { return (db - this.floor) / -this.floor * 100 },
      }
    </script>
    """
  end
end
