defmodule TwitchToolsWeb.QueuesLive do
  @moduledoc "Dashboard screen to configure and watch the queues."
  use TwitchToolsWeb, :live_view

  alias TwitchService.Queues
  alias TwitchService.Queues.Queue

  @test_defaults %{
    "queue" => "",
    "type" => "timer",
    "label" => "",
    "seconds" => "10",
    "group" => "",
    "file" => "",
    "output" => "",
    "volume" => "100"
  }

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Queues.subscribe()
      :timer.send_interval(1000, :clock)
    end

    {:ok,
     socket
     |> assign(page_title: "Queues", test: @test_defaults, editing: nil, form: nil)
     |> assign(outputs: Enum.map(TwitchService.Audio.enabled_outputs(), &(&1.label || &1.name)))
     |> load()}
  end

  defp load(socket) do
    assign(socket, snapshot: Queues.snapshot(), now: DateTime.utc_now())
  end

  @impl true
  def handle_info(:queues_changed, socket), do: {:noreply, load(socket)}
  def handle_info(:clock, socket), do: {:noreply, assign(socket, now: DateTime.utc_now())}

  @impl true
  def handle_event("pause_all", _, socket) do
    if socket.assigns.snapshot.paused_all, do: Queues.resume_all(), else: Queues.pause_all()
    {:noreply, load(socket)}
  end

  def handle_event(event, %{"id" => id}, socket)
      when event in ~w(pause resume skip clear replay delete) do
    id = String.to_integer(id)

    case event do
      "pause" -> Queues.pause(id)
      "resume" -> Queues.resume(id)
      "skip" -> Queues.skip(id)
      "clear" -> Queues.clear(id)
      "replay" -> Queues.replay(id)
      "delete" -> Queues.delete_queue(id)
    end

    {:noreply, load(socket)}
  end

  def handle_event("edit", %{"queue" => "new"}, socket) do
    {:noreply, assign(socket, editing: :new, form: form_params(%Queue{}, [], []))}
  end

  def handle_event("edit", %{"queue" => id}, socket) do
    id = String.to_integer(id)

    case Enum.find(socket.assigns.snapshot.queues, &(&1.queue.id == id)) do
      nil ->
        {:noreply, socket}

      view ->
        form = form_params(view.queue, view.exclusive, view.holds)
        {:noreply, assign(socket, editing: id, form: form)}
    end
  end

  def handle_event("cancel", _, socket), do: {:noreply, assign(socket, editing: nil)}

  def handle_event("change", %{"settings" => params}, socket),
    do: {:noreply, assign(socket, form: params)}

  def handle_event("save", %{"settings" => params}, socket) do
    rules = %{exclusive: ids(params["exclusive"]), holds: ids(params["holds"])}

    result =
      case socket.assigns.editing do
        :new -> Queues.create_queue(params, rules)
        id -> Queues.update_queue(id, params, rules)
      end

    case result do
      {:ok, _} ->
        {:noreply, socket |> clear_flash() |> assign(editing: nil) |> load()}

      {:error, reason} ->
        {:noreply, socket |> assign(form: params) |> put_flash(:error, explain(reason))}
    end
  end

  def handle_event("test_change", %{"test" => params}, socket),
    do: {:noreply, assign(socket, test: Map.merge(socket.assigns.test, params))}

  def handle_event("test", %{"test" => params}, socket) do
    test = Map.merge(socket.assigns.test, params)
    socket = assign(socket, test: test)

    queue =
      case Integer.parse(test["queue"]) do
        {id, ""} -> id
        _ -> with %{queue: %{id: id}} <- List.first(socket.assigns.snapshot.queues), do: id
      end

    case queue && Queues.add(queue, test["type"], payload(test)) do
      {:ok, _} -> {:noreply, socket |> clear_flash() |> load()}
      {:error, reason} -> {:noreply, put_flash(socket, :error, explain(reason))}
      nil -> {:noreply, put_flash(socket, :error, "Create a queue first.")}
    end
  end

  defp payload(%{"type" => "sound"} = test) do
    %{"file" => test["file"], "output" => test["output"], "volume" => number(test["volume"])}
  end

  defp payload(test) do
    %{"label" => test["label"], "group" => test["group"], "seconds" => number(test["seconds"])}
  end

  defp number(text) do
    case Float.parse(text) do
      {n, ""} -> n
      _ -> nil
    end
  end

  defp ids(nil), do: []
  defp ids(list), do: for(id <- list, id != "", do: String.to_integer(id))

  defp form_params(queue, exclusive, holds) do
    %{
      "name" => queue.name,
      "priority" => queue.priority,
      "max_at_once" => queue.max_at_once,
      "max_wait" => queue.max_wait,
      "time_limit" => queue.time_limit,
      "group_items" => to_string(queue.group_items),
      "exclusive" => Enum.map(exclusive, &to_string/1),
      "holds" => Enum.map(holds, &to_string/1)
    }
  end

  defp explain(%Ecto.Changeset{errors: [{field, {message, opts}} | _]}) do
    message = Enum.reduce(opts, message, fn {k, v}, m -> String.replace(m, "%{#{k}}", "#{inspect(v)}") end)
    "#{Phoenix.Naming.humanize(field)} #{message}"
  end

  defp explain(:circular_hold), do: "Those queues would hold each other back in a circle."
  defp explain(reason) when is_binary(reason), do: String.capitalize(reason)
  defp explain(reason), do: "Could not do that: #{inspect(reason)}"

  defp names(ids, snapshot) do
    snapshot.queues
    |> Enum.filter(&(&1.queue.id in ids))
    |> Enum.map_join(", ", & &1.queue.name)
  end

  defp state_text(view, snapshot) do
    cond do
      snapshot.paused_all -> "All paused"
      view.queue.paused -> "Paused"
      view.held_by != [] -> "Held back by #{names(view.held_by, snapshot)}"
      view.waiting != [] and view.busy != [] -> "Waiting for #{names(view.busy, snapshot)}"
      view.running != [] -> "Running"
      true -> "Idle"
    end
  end

  defp seconds(from, to), do: duration(DateTime.diff(to, from, :millisecond) / 1000)

  defp duration(s) when s < 60, do: "#{max(trunc(s), 0)}s"
  defp duration(s), do: "#{div(trunc(s), 60)}m #{rem(trunc(s), 60)}s"

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.dashboard flash={@flash}>
      <.link href={~p"/dashboard"} class="link">&larr; Games</.link>

      <div class="flex items-center justify-between gap-3">
        <h1 class="text-2xl font-semibold">Queues</h1>
        <div class="flex gap-2">
          <button id="new-queue" class="btn btn-sm" phx-click="edit" phx-value-queue="new">
            <.icon name="hero-plus" class="size-4" /> New queue
          </button>
          <button
            id="pause-all"
            class={["btn btn-sm", if(@snapshot.paused_all, do: "btn-success", else: "btn-warning")]}
            phx-click="pause_all"
          >
            {if @snapshot.paused_all, do: "Resume all", else: "Pause all"}
          </button>
        </div>
      </div>

      <div :if={@editing == :new} class="rounded-box border border-primary p-4">
        <h2 class="font-semibold mb-2">New queue</h2>
        <.settings form={@form} others={Enum.map(@snapshot.queues, & &1.queue)} />
      </div>

      <section
        :for={view <- @snapshot.queues}
        id={"queue-#{view.queue.id}"}
        class="rounded-box border border-base-300 p-4 space-y-3"
      >
        <header class="flex flex-wrap items-center gap-2">
          <h2 class="text-lg font-semibold">{view.queue.name}</h2>
          <span class="badge badge-ghost">priority {view.queue.priority}</span>
          <span class="badge badge-outline">{state_text(view, @snapshot)}</span>
          <div class="ml-auto flex gap-1">
            <button
              class="btn btn-xs"
              phx-click={if view.queue.paused, do: "resume", else: "pause"}
              phx-value-id={view.queue.id}
            >
              {if view.queue.paused, do: "Resume", else: "Pause"}
            </button>
            <button
              class="btn btn-xs btn-ghost"
              phx-click="clear"
              phx-value-id={view.queue.id}
              data-confirm="Remove everything waiting in this queue?"
            >
              Clear
            </button>
            <button class="btn btn-xs btn-ghost" phx-click="edit" phx-value-queue={view.queue.id}>
              Settings
            </button>
          </div>
        </header>

        <p :if={view.exclusive != []} class="text-xs opacity-60">
          Never at the same time as {names(view.exclusive, @snapshot)}
        </p>
        <p :if={view.holds != []} class="text-xs opacity-60">
          Holds back {names(view.holds, @snapshot)}
        </p>

        <div :if={@editing == view.queue.id} class="rounded-box bg-base-200 p-3">
          <.settings
            form={@form}
            others={for v <- @snapshot.queues, v.queue.id != view.queue.id, do: v.queue}
          />
          <button
            class="btn btn-xs btn-error btn-outline mt-2"
            phx-click="delete"
            phx-value-id={view.queue.id}
            data-confirm="Delete this queue and its items?"
          >
            Delete queue
          </button>
        </div>

        <div :for={entry <- view.running} class="flex items-center gap-2 rounded-box bg-primary/10 p-2">
          <span class="loading loading-spinner loading-xs"></span>
          <span class="font-semibold">{Queues.title(entry)}</span>
          <span class="text-xs opacity-60">
            for {seconds(entry.started_at, @now)} · waited {seconds(entry.queued_at, entry.started_at)}
          </span>
          <button class="btn btn-xs ml-auto" phx-click="skip" phx-value-id={entry.id}>Skip</button>
        </div>

        <div :if={view.waiting != []}>
          <h3 class="text-xs font-semibold uppercase opacity-60">
            Up next ({length(view.waiting)})
          </h3>
          <ol class="divide-y divide-base-300">
            <li :for={entry <- Enum.take(view.waiting, 10)} class="flex items-center gap-2 py-1">
              <span>{Queues.title(entry)}</span>
              <span class="text-xs opacity-60">waiting {seconds(entry.queued_at, @now)}</span>
              <button class="btn btn-xs btn-ghost ml-auto" phx-click="skip" phx-value-id={entry.id}>
                Remove
              </button>
            </li>
          </ol>
          <p :if={length(view.waiting) > 10} class="text-xs opacity-60">
            and {length(view.waiting) - 10} more
          </p>
        </div>

        <div :if={view.history != []}>
          <h3 class="text-xs font-semibold uppercase opacity-60">Recent</h3>
          <ul>
            <li :for={entry <- view.history} class="flex items-center gap-2 text-sm">
              <span class={[
                "badge badge-xs",
                entry.status == "done" && "badge-success",
                entry.status == "failed" && "badge-error"
              ]}>
                {entry.status}
              </span>
              <span>{Queues.title(entry)}</span>
              <span :if={entry.started_at} class="text-xs opacity-60">
                waited {seconds(entry.queued_at, entry.started_at)}
              </span>
              <span :if={entry.error} class="text-xs text-error">{entry.error}</span>
              <button class="btn btn-xs btn-ghost ml-auto" phx-click="replay" phx-value-id={entry.id}>
                Replay
              </button>
            </li>
          </ul>
        </div>

        <p :if={view.wait} class="text-xs opacity-60">
          Wait over the last 24 h: {duration(view.wait.average)} on average, {duration(
            view.wait.longest
          )} at most
        </p>
      </section>

      <form
        id="test-item"
        phx-change="test_change"
        phx-submit="test"
        class="rounded-box bg-base-200 p-4 grid grid-cols-2 gap-2"
      >
        <h2 class="col-span-2 font-semibold">Add a test item</h2>
        <label class="text-sm">
          Queue
          <select name="test[queue]" class="select select-sm w-full">
            {Phoenix.HTML.Form.options_for_select(
              Enum.map(@snapshot.queues, &{&1.queue.name, &1.queue.id}),
              @test["queue"]
            )}
          </select>
        </label>
        <label class="text-sm">
          Type
          <select name="test[type]" class="select select-sm w-full">
            {Phoenix.HTML.Form.options_for_select(
              [{"Timer (does nothing)", "timer"}, {"Sound", "sound"}],
              @test["type"]
            )}
          </select>
        </label>
        <%= if @test["type"] == "sound" do %>
          <.field name="file" label="File (in the sounds folder)" value={@test["file"]} />
          <label class="text-sm">
            Output
            <select name="test[output]" class="select select-sm w-full">
              {Phoenix.HTML.Form.options_for_select(@outputs, @test["output"])}
            </select>
          </label>
          <.field name="volume" label="Volume (0-200)" value={@test["volume"]} />
        <% else %>
          <.field name="label" label="Label" value={@test["label"]} />
          <.field name="seconds" label="Seconds" value={@test["seconds"]} />
          <.field name="group" label="Group (same text merges)" value={@test["group"]} />
        <% end %>
        <button class="btn btn-sm btn-primary col-span-2">Add</button>
      </form>
    </Layouts.dashboard>
    """
  end

  attr :name, :string, required: true
  attr :label, :string, required: true
  attr :value, :string, required: true

  defp field(assigns) do
    ~H"""
    <label class="text-sm">
      {@label}
      <input type="text" name={"test[#{@name}]"} value={@value} class="input input-sm w-full" />
    </label>
    """
  end

  attr :form, :map, required: true
  attr :others, :list, required: true

  defp settings(assigns) do
    ~H"""
    <form id="settings" phx-change="change" phx-submit="save" class="grid grid-cols-2 gap-2">
      <label :for={{key, label, type} <- [
        {"name", "Name", "text"},
        {"priority", "Priority (higher goes first)", "number"},
        {"max_at_once", "Items at once", "number"},
        {"max_wait", "Expire after waiting (s, empty: never)", "number"},
        {"time_limit", "Time limit per item (s, empty: none)", "number"}
      ]} class="text-sm">
        {label}
        <input type={type} name={"settings[#{key}]"} value={@form[key]} class="input input-sm w-full" />
      </label>
      <label class="flex items-center gap-2 text-sm">
        <input type="hidden" name="settings[group_items]" value="false" />
        <input
          type="checkbox"
          name="settings[group_items]"
          value="true"
          checked={@form["group_items"] == "true"}
          class="checkbox checkbox-sm"
        /> Group similar items
      </label>
      <fieldset
        :for={{key, label} <- [{"exclusive", "Never at the same time as"}, {"holds", "Holds back"}]}
        class="text-sm"
      >
        <legend class="font-semibold">{label}</legend>
        <p :if={@others == []} class="opacity-60">No other queue yet.</p>
        <label :for={other <- @others} class="flex items-center gap-2">
          <input
            type="checkbox"
            name={"settings[#{key}][]"}
            value={other.id}
            checked={to_string(other.id) in List.wrap(@form[key])}
            class="checkbox checkbox-xs"
          />
          {other.name}
        </label>
      </fieldset>
      <div class="col-span-2 flex gap-2">
        <button class="btn btn-sm btn-primary">Save</button>
        <button type="button" class="btn btn-sm btn-ghost" phx-click="cancel">Cancel</button>
      </div>
    </form>
    """
  end
end
