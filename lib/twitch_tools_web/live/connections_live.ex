defmodule TwitchToolsWeb.ConnectionsLive do
  @moduledoc """
  Dashboard screen for plugin connections. Forms are built from what each plugin
  describes, so a new plugin needs no change here.
  """
  use TwitchToolsWeb, :live_view

  alias TwitchService.{Plugins, Queues}

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket), do: Plugins.subscribe()

    {:ok,
     socket
     |> assign(page_title: "Connections", editing: nil, form: %{}, tries: %{})
     |> assign(queues: Enum.map(Queues.snapshot().queues, &{&1.queue.name, &1.queue.id}))
     |> load()}
  end

  defp load(socket), do: assign(socket, connections: Plugins.list())

  @impl true
  def handle_info(:plugins_changed, socket) do
    socket = load(socket)
    # choices may have become available
    tries = Map.new(socket.assigns.tries, fn {id, try} -> {id, with_options(id, try)} end)
    {:noreply, assign(socket, tries: tries)}
  end

  def handle_info(_event, socket), do: {:noreply, socket}

  @impl true
  def handle_event("new", _, socket) do
    case Plugins.installed() do
      [plugin | _] ->
        {:noreply, assign(socket, editing: :new, form: %{"plugin" => plugin.id(), "config" => %{}})}

      [] ->
        {:noreply, put_flash(socket, :error, "No plugin is installed.")}
    end
  end

  def handle_event("edit", %{"id" => id}, socket) do
    id = String.to_integer(id)

    case Enum.find(socket.assigns.connections, &(&1.id == id)) do
      nil ->
        {:noreply, socket}

      c ->
        config = Map.new(c.config, fn {k, v} -> {k, to_string(v)} end)
        form = %{"plugin" => c.plugin, "name" => c.name, "config" => config}
        {:noreply, assign(socket, editing: id, form: form)}
    end
  end

  def handle_event("cancel", _, socket), do: {:noreply, assign(socket, editing: nil)}

  def handle_event("change", %{"connection" => params}, socket),
    do: {:noreply, assign(socket, form: Map.merge(socket.assigns.form, params))}

  def handle_event("save", %{"connection" => params}, socket) do
    id = if socket.assigns.editing == :new, do: nil, else: socket.assigns.editing
    params = Map.merge(socket.assigns.form, params)

    case Plugins.save(id, params) do
      {:ok, _} -> {:noreply, socket |> clear_flash() |> assign(editing: nil) |> load()}
      {:error, reason} -> {:noreply, socket |> assign(form: params) |> flash_error(reason)}
    end
  end

  def handle_event("toggle", %{"id" => id}, socket) do
    id = String.to_integer(id)

    with %{enabled: enabled} <- Enum.find(socket.assigns.connections, &(&1.id == id)),
         do: Plugins.set_enabled(id, not enabled)

    {:noreply, load(socket)}
  end

  def handle_event("delete", %{"id" => id}, socket) do
    Plugins.delete(String.to_integer(id))
    {:noreply, load(socket)}
  end

  def handle_event("try_change", %{"try" => params}, socket) do
    id = String.to_integer(params["id"])
    {:noreply, put_try(socket, id, params)}
  end

  def handle_event("try", %{"try" => params} = event, socket) do
    id = String.to_integer(params["id"])
    socket = put_try(socket, id, params)
    try = socket.assigns.tries[id]

    with %{} = connection <- Enum.find(socket.assigns.connections, &(&1.id == id)),
         {:ok, action} <- find_action(connection, try["action"]) do
      {:noreply, run(event["do"], socket, connection, action, try)}
    else
      _ -> {:noreply, socket}
    end
  end

  defp run("queue", socket, connection, action, try) do
    payload = %{
      "connection" => connection.name,
      "action" => action.id,
      "params" => values(action, try),
      "seconds" => seconds(try["seconds"])
    }

    case Queues.add(String.to_integer(try["queue"]), "action", payload) do
      {:ok, _} -> put_flash(socket, :info, "Added to the queue.")
      {:error, reason} -> flash_error(socket, reason)
    end
  end

  defp run(_now, socket, connection, action, try) do
    case Plugins.perform(connection.id, action.id, values(action, try)) do
      {:ok, _} -> put_flash(socket, :info, "Done.")
      {:error, reason} -> flash_error(socket, reason)
    end
  end

  defp values(action, try) do
    Map.new(action.fields, fn
      %{type: :boolean, key: key} -> {key, try[key] == "true"}
      %{key: key} -> {key, try[key] || ""}
    end)
  end

  defp seconds(text) do
    case Float.parse(text || "") do
      {n, ""} when n > 0 -> n
      _ -> nil
    end
  end

  defp put_try(socket, id, params) do
    assign(socket, tries: Map.put(socket.assigns.tries, id, with_options(id, params)))
  end

  defp with_options(id, try) do
    Map.put(try, "options", Plugins.options(id, try["action"], try))
  end

  defp find_action(connection, action_id) do
    with {:ok, plugin} <- Plugins.fetch_plugin(connection.plugin),
         %{} = action <- Enum.find(plugin.actions(), &(&1.id == action_id)) do
      {:ok, action}
    end
  end

  # the state of the "try" form, with a first action selected by default
  defp try_state(tries, connection) do
    Map.get_lazy(tries, connection.id, fn ->
      [first | _] = actions(connection)
      with_options(connection.id, %{"action" => first.id})
    end)
  end

  defp actions(connection) do
    case Plugins.fetch_plugin(connection.plugin) do
      {:ok, plugin} -> plugin.actions()
      _ -> []
    end
  end

  defp config_fields(plugin_id) do
    case Plugins.fetch_plugin(plugin_id) do
      {:ok, plugin} -> plugin.config_fields()
      _ -> []
    end
  end

  defp plugin_name(id) do
    case Plugins.fetch_plugin(id) do
      {:ok, plugin} -> plugin.name()
      _ -> id
    end
  end

  defp flash_error(socket, %Ecto.Changeset{errors: [{field, {message, _}} | _]}),
    do: put_flash(socket, :error, "#{Phoenix.Naming.humanize(field)} #{message}")

  defp flash_error(socket, reason) when is_binary(reason), do: put_flash(socket, :error, reason)

  defp flash_error(socket, reason),
    do: put_flash(socket, :error, reason |> to_string() |> String.replace("_", " "))

  defp status_text(:connected), do: "Connected"
  defp status_text(:connecting), do: "Connecting…"
  defp status_text(:disabled), do: "Disabled"
  defp status_text(:not_installed), do: "Plugin not installed"
  defp status_text({:error, reason}), do: "Not connected: #{reason}"

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.dashboard flash={@flash}>
      <.link href={~p"/dashboard"} class="link">&larr; Games</.link>

      <div class="flex items-center justify-between">
        <h1 class="text-2xl font-semibold">Connections</h1>
        <button id="new-connection" class="btn btn-sm" phx-click="new">
          <.icon name="hero-plus" class="size-4" /> New connection
        </button>
      </div>

      <div :if={@editing == :new} class="rounded-box border border-primary p-4">
        <.connection_form form={@form} new={true} />
      </div>

      <p :if={@connections == [] and @editing != :new} class="text-sm opacity-60">
        Nothing connected yet.
      </p>

      <section
        :for={c <- @connections}
        id={"connection-#{c.id}"}
        class="rounded-box border border-base-300 p-4 space-y-3"
      >
        <header class="flex flex-wrap items-center gap-2">
          <h2 class="text-lg font-semibold">{c.name}</h2>
          <span class="badge badge-ghost">{plugin_name(c.plugin)}</span>
          <span class={[
            "badge",
            if(c.status == :connected, do: "badge-success", else: "badge-outline")
          ]}>
            {status_text(c.status)}
          </span>
          <div class="ml-auto flex gap-1">
            <button class="btn btn-xs" phx-click="toggle" phx-value-id={c.id}>
              {if c.enabled, do: "Disable", else: "Enable"}
            </button>
            <button class="btn btn-xs btn-ghost" phx-click="edit" phx-value-id={c.id}>Settings</button>
            <button
              class="btn btn-xs btn-ghost text-error"
              phx-click="delete"
              phx-value-id={c.id}
              data-confirm="Remove this connection?"
            >
              Remove
            </button>
          </div>
        </header>

        <div :if={@editing == c.id} class="rounded-box bg-base-200 p-3">
          <.connection_form form={@form} new={false} />
        </div>

        <.try_form
          :if={c.status == :connected and actions(c) != []}
          connection={c}
          actions={actions(c)}
          state={try_state(@tries, c)}
          queues={@queues}
        />
      </section>
    </Layouts.dashboard>
    """
  end

  attr :form, :map, required: true
  attr :new, :boolean, required: true

  defp connection_form(assigns) do
    ~H"""
    <form id="connection-form" phx-change="change" phx-submit="save" class="grid grid-cols-2 gap-2">
      <label :if={@new} class="text-sm">
        Type
        <select name="connection[plugin]" class="select select-sm w-full">
          {Phoenix.HTML.Form.options_for_select(
            Enum.map(Plugins.installed(), &{&1.name(), &1.id()}),
            @form["plugin"]
          )}
        </select>
      </label>
      <label class="text-sm">
        Name
        <input name="connection[name]" value={@form["name"]} class="input input-sm w-full" />
      </label>
      <label :for={field <- config_fields(@form["plugin"])} class="text-sm">
        {field.label}
        <input
          type={to_string(field.type)}
          name={"connection[config][#{field.key}]"}
          value={@form["config"][field.key]}
          placeholder={
            if(field.type == :password and not @new,
              do: "unchanged",
              else: field[:default]
            )
          }
          autocomplete="off"
          class="input input-sm w-full"
        />
        <span :if={field[:help]} class="block text-xs opacity-60">{field.help}</span>
      </label>
      <div class="col-span-2 flex gap-2">
        <button class="btn btn-sm btn-primary">Save</button>
        <button type="button" class="btn btn-sm btn-ghost" phx-click="cancel">Cancel</button>
      </div>
    </form>
    """
  end

  attr :connection, :map, required: true
  attr :actions, :list, required: true
  attr :state, :map, required: true
  attr :queues, :list, required: true

  defp try_form(assigns) do
    assigns =
      assign(assigns,
        action: Enum.find(assigns.actions, hd(assigns.actions), &(&1.id == assigns.state["action"]))
      )

    ~H"""
    <form
      id={"try-#{@connection.id}"}
      phx-change="try_change"
      phx-submit="try"
      class="grid grid-cols-2 gap-2"
    >
      <input type="hidden" name="try[id]" value={@connection.id} />
      <label class="text-sm col-span-2">
        Action
        <select name="try[action]" class="select select-sm w-full">
          {Phoenix.HTML.Form.options_for_select(Enum.map(@actions, &{&1.label, &1.id}), @action.id)}
        </select>
      </label>
      <label :for={field <- @action.fields} class="text-sm">
        {field.label}
        <select name={"try[#{field.key}]"} class="select select-sm w-full">
          <%= if field.type == :boolean do %>
            {Phoenix.HTML.Form.options_for_select([{"Yes", "true"}, {"No", "false"}], @state[field.key])}
          <% else %>
            <option value="">Choose…</option>
            {Phoenix.HTML.Form.options_for_select(
              Map.get(@state["options"], field.key, []),
              @state[field.key]
            )}
          <% end %>
        </select>
      </label>
      <label class="text-sm">
        Restore after (seconds, queue only)
        <input name="try[seconds]" value={@state["seconds"]} class="input input-sm w-full" />
      </label>
      <label class="text-sm">
        Queue
        <select name="try[queue]" class="select select-sm w-full">
          {Phoenix.HTML.Form.options_for_select(@queues, @state["queue"])}
        </select>
      </label>
      <div class="col-span-2 flex gap-2">
        <button class="btn btn-sm btn-primary" name="do" value="now">Run now</button>
        <button class="btn btn-sm" name="do" value="queue" disabled={@queues == []}>
          Add to queue
        </button>
      </div>
    </form>
    """
  end
end
