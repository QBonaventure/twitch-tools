defmodule TwitchService.Plugins.Connection do
  @moduledoc """
  Keeps one connection alive: starts the plugin's client and starts it again,
  waiting longer each time, when it stops.
  """
  use GenServer, restart: :transient

  alias TwitchService.Plugins

  @connect_timeout 10_000
  @max_delay 30_000

  def start_link({record, plugin, config}) do
    GenServer.start_link(__MODULE__, {record, plugin, config}, name: via(record.id))
  end

  def via(id), do: {:via, Registry, {TwitchService.Plugins.Registry, id}}

  @impl true
  def init({record, plugin, config}) do
    Process.flag(:trap_exit, true)

    state = %{
      record: record,
      plugin: plugin,
      config: config,
      client: nil,
      status: :connecting,
      delay: 1_000,
      reason: nil,
      timer: nil
    }

    {:ok, state, {:continue, :connect}}
  end

  @impl true
  def handle_continue(:connect, state), do: {:noreply, connect(state)}

  @impl true
  def handle_call(:status, _from, state), do: {:reply, state.status, state}

  def handle_call(:client, _from, %{status: :connected} = state),
    do: {:reply, {:ok, state.plugin, state.client}, state}

  def handle_call(:client, _from, state), do: {:reply, {:error, :not_connected}, state}

  @impl true
  def handle_info(:connect, state), do: {:noreply, connect(state)}

  def handle_info({:plugin_connected, client}, %{client: client} = state) do
    cancel(state.timer)
    {:noreply, set_status(%{state | delay: 1_000, reason: nil, timer: nil}, :connected)}
  end

  def handle_info({:plugin_down, client, reason}, %{client: client} = state),
    do: {:noreply, %{state | reason: reason}}

  def handle_info({:plugin_event, client, name, data}, %{client: client} = state) do
    Plugins.broadcast({:plugin_event, state.record.name, name, data})
    {:noreply, state}
  end

  # frequent data such as audio levels, only for those who ask
  def handle_info({:plugin_stream, client, name, data}, %{client: client} = state) do
    Phoenix.PubSub.broadcast(
      TwitchTools.PubSub,
      Plugins.stream_topic(state.record.id, name),
      {:plugin_stream, name, data}
    )

    {:noreply, state}
  end

  def handle_info({:connect_timeout, client}, %{client: client, status: :connecting} = state) do
    Process.exit(client, :kill)
    {:noreply, %{state | reason: "no answer"}}
  end

  def handle_info({:EXIT, client, reason}, %{client: client} = state) when is_pid(client) do
    {:noreply, retry(state, state.reason || describe(reason))}
  end

  def handle_info(_other, state), do: {:noreply, state}

  # The client is linked but traps nothing: stop it with us.
  @impl true
  def terminate(_reason, %{client: client}) when is_pid(client), do: Process.exit(client, :kill)
  def terminate(_reason, _state), do: :ok

  defp connect(state) do
    cancel(state.timer)

    case state.plugin.start_client(state.config, self()) do
      {:ok, client} ->
        timer = Process.send_after(self(), {:connect_timeout, client}, @connect_timeout)
        %{state | client: client, timer: timer, reason: nil}

      {:error, reason} ->
        retry(state, describe(reason))
    end
  end

  defp retry(state, reason) do
    cancel(state.timer)
    Process.send_after(self(), :connect, state.delay)

    %{state | client: nil, timer: nil, reason: nil, delay: min(state.delay * 2, @max_delay)}
    |> set_status({:error, reason})
  end

  defp set_status(state, status) do
    if status != state.status, do: Plugins.broadcast(:plugins_changed)
    %{state | status: status}
  end

  defp cancel(nil), do: :ok
  defp cancel(timer), do: Process.cancel_timer(timer)

  defp describe(%{__exception__: true} = error), do: Exception.message(error)
  defp describe({:shutdown, reason}), do: describe(reason)
  defp describe(reason) when is_binary(reason), do: reason
  defp describe(reason), do: String.slice(inspect(reason), 0, 200)
end
