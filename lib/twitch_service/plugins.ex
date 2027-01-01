defmodule TwitchService.Plugins do
  @moduledoc """
  Connections to other services and devices, set up on
  `/dashboard/connections`.

      TwitchService.Plugins.perform("Main OBS", "switch_scene", %{"scene" => "BRB"})

  To go through a queue, and be undone after a while:

      TwitchService.Queues.add("Main", "action", %{
        "connection" => "Main OBS",
        "action" => "set_filter",
        "params" => %{"source" => "Camera", "filter" => "Black and white", "enabled" => true},
        "seconds" => 600
      })

  `subscribe/0` gives `:plugins_changed` and `{:plugin_event, connection, name, data}`.
  See `TwitchService.Plugins.Plugin` to write a plugin.
  """
  import Ecto.Query

  alias TwitchService.Plugins.{Connection, ConnectionSupervisor, Record, Secret}
  alias TwitchTools.Repo

  @topic "plugins"

  @doc "The installed plugins."
  def installed, do: Application.get_env(:twitch_tools, :plugins, [])

  def fetch_plugin(id) do
    case Enum.find(installed(), &(&1.id() == id)) do
      nil -> {:error, :unknown_plugin}
      plugin -> {:ok, plugin}
    end
  end

  def subscribe, do: Phoenix.PubSub.subscribe(TwitchTools.PubSub, @topic)

  @doc false
  def broadcast(message), do: Phoenix.PubSub.broadcast(TwitchTools.PubSub, @topic, message)

  @doc false
  def stream_topic(connection_id, name), do: "#{@topic}:#{connection_id}:#{name}"

  @doc "Receive `{:plugin_stream, name, data}` from one connection (audio levels...)."
  def subscribe_stream(connection_id, name),
    do: Phoenix.PubSub.subscribe(TwitchTools.PubSub, stream_topic(connection_id, name))

  @doc "Saved connections with their status, without their secrets."
  def list do
    for record <- Repo.all(from(r in Record, order_by: r.name)) do
      %{
        id: record.id,
        name: record.name,
        plugin: record.plugin,
        enabled: record.enabled,
        config: hide_secrets(record),
        status: status(record)
      }
    end
  end

  def status(%Record{} = record) do
    cond do
      match?({:error, _}, fetch_plugin(record.plugin)) -> :not_installed
      not record.enabled -> :disabled
      true -> with_connection(record.id, :connecting, &GenServer.call(&1, :status, 15_000))
    end
  end

  @doc """
  Creates (`id` nil) or changes a connection. `attrs` holds "plugin", "name" and
  "config". A blank password keeps the saved one.
  """
  def save(id, attrs) do
    record = if id, do: Repo.get!(Record, id), else: %Record{}
    plugin_id = record.plugin || attrs["plugin"]

    with {:ok, plugin} <- fetch_plugin(plugin_id),
         {:ok, config} <- build_config(plugin, attrs["config"] || %{}, record.config),
         changes = %{"plugin" => plugin_id, "name" => attrs["name"], "config" => config},
         {:ok, saved} <- record |> Record.changeset(changes) |> Repo.insert_or_update() do
      restart(saved)
      broadcast(:plugins_changed)
      {:ok, saved}
    end
  end

  def set_enabled(id, enabled) do
    record = Repo.get!(Record, id) |> Ecto.Changeset.change(enabled: enabled) |> Repo.update!()
    restart(record)
    broadcast(:plugins_changed)
  end

  def delete(id) do
    stop(id)
    Repo.delete_all(where(Record, id: ^id))
    broadcast(:plugins_changed)
  end

  def start_enabled do
    Enum.each(Repo.all(where(Record, enabled: true)), &start/1)
  end

  @doc "Runs an action of a connection, given by name or id, right away."
  def perform(connection, action, params) do
    with {:ok, plugin, client} <- client(connection) do
      plugin.perform(client, action, params)
    end
  end

  @doc "The values offered for an action's choices. Empty when not connected."
  def options(connection, action, params) do
    case client(connection) do
      {:ok, plugin, client} -> plugin.options(client, action, params)
      _ -> %{}
    end
  end

  def client(connection) do
    record =
      case connection do
        id when is_integer(id) -> Repo.get(Record, id)
        name when is_binary(name) -> Repo.get_by(Record, name: name)
      end

    case record do
      nil -> {:error, :unknown_connection}
      record -> with_connection(record.id, {:error, :not_connected}, &GenServer.call(&1, :client, 15_000))
    end
  end

  defp with_connection(id, default, fun) do
    case Registry.lookup(TwitchService.Plugins.Registry, id) do
      [{pid, _}] -> fun.(pid)
      [] -> default
    end
  end

  defp restart(record) do
    stop(record.id)
    if record.enabled, do: start(record)
  end

  defp start(record) do
    with {:ok, plugin} <- fetch_plugin(record.plugin) do
      child = {Connection, {record, plugin, reveal(plugin, record.config)}}
      DynamicSupervisor.start_child(ConnectionSupervisor, child)
    end
  end

  defp stop(id) do
    with_connection(id, :ok, &DynamicSupervisor.terminate_child(ConnectionSupervisor, &1))
    # the registry learns of the exit asynchronously
    wait_until_gone(id, 100)
  end

  defp wait_until_gone(id, tries) do
    if tries > 0 and Registry.lookup(TwitchService.Plugins.Registry, id) != [] do
      Process.sleep(5)
      wait_until_gone(id, tries - 1)
    end
  end

  defp build_config(plugin, input, saved) do
    Enum.reduce_while(plugin.config_fields(), {:ok, %{}}, fn field, {:ok, config} ->
      key = field.key
      value = input |> Map.get(key, "") |> to_string() |> String.trim()

      cond do
        value == "" and field.type == :password ->
          {:cont, {:ok, Map.put(config, key, saved[key])}}

        value == "" and field[:required] ->
          {:halt, {:error, "#{field.label} is required"}}

        value == "" ->
          {:cont, {:ok, Map.put(config, key, field[:default])}}

        field.type == :password ->
          {:cont, {:ok, Map.put(config, key, Secret.encrypt(value))}}

        field.type == :number ->
          case Integer.parse(value) do
            {number, ""} -> {:cont, {:ok, Map.put(config, key, number)}}
            _ -> {:halt, {:error, "#{field.label} must be a whole number"}}
          end

        true ->
          {:cont, {:ok, Map.put(config, key, value)}}
      end
    end)
  end

  defp reveal(plugin, config) do
    for field <- plugin.config_fields(), field.type == :password, reduce: config do
      config -> Map.update(config, field.key, nil, &Secret.decrypt/1)
    end
  end

  defp hide_secrets(record) do
    case fetch_plugin(record.plugin) do
      {:ok, plugin} ->
        secrets = for f <- plugin.config_fields(), f.type == :password, do: f.key
        Map.drop(record.config, secrets)

      _ ->
        %{}
    end
  end
end
