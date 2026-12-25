defmodule TwitchService.EventSub.Manager do
  @moduledoc """
  Owns the EventSub connection lifecycle.

  - Connects on boot and reconnects with backoff if the socket dies.
  - On a Twitch `session_reconnect`, opens the new connection first and only
    closes the old one once the new one is welcomed, so no messages are lost.
  """
  use GenServer
  require Logger

  alias TwitchService.EventSub.Client

  @max_backoff 30_000

  def start_link(_opts), do: GenServer.start_link(__MODULE__, nil, name: __MODULE__)

  @impl true
  def init(_) do
    send(self(), :connect)
    {:ok, %{current: nil, pending: nil, backoff: 1_000}}
  end

  @impl true
  def handle_info(:connect, %{current: nil} = state) do
    case start_client(Client.default_url(), subscribe: true) do
      {:ok, conn} ->
        {:noreply, %{state | current: conn}}

      :error ->
        {:noreply, schedule_reconnect(state)}
    end
  end

  def handle_info(:connect, state), do: {:noreply, state}

  # Twitch asked us to move to a new URL.
  def handle_info({:reconnect, url}, %{pending: nil} = state) do
    case start_client(url, subscribe: false) do
      {:ok, conn} -> {:noreply, %{state | pending: conn}}
      :error -> {:noreply, state}
    end
  end

  def handle_info({:reconnect, _url}, state), do: {:noreply, state}

  # New connection is ready after a reconnect: swap and close the old one.
  def handle_info({:connected, pid}, %{pending: {pid, _ref} = pending, current: old} = state) do
    with {old_pid, old_ref} <- old do
      Process.demonitor(old_ref, [:flush])
      send(old_pid, :close_now)
    end

    {:noreply, %{state | current: pending, pending: nil, backoff: 1_000}}
  end

  # Fresh connection subscribed successfully.
  def handle_info({:connected, pid}, %{current: {pid, _}} = state) do
    {:noreply, %{state | backoff: 1_000}}
  end

  def handle_info({:connected, _pid}, state), do: {:noreply, state}

  def handle_info({:DOWN, ref, :process, _pid, reason}, %{current: {_, ref}} = state) do
    Logger.warning("EventSub: connection down (#{inspect(reason)})")
    {:noreply, schedule_reconnect(%{state | current: nil})}
  end

  def handle_info({:DOWN, ref, :process, _pid, _reason}, %{pending: {_, ref}} = state) do
    {:noreply, %{state | pending: nil}}
  end

  def handle_info(_other, state), do: {:noreply, state}

  defp start_client(url, opts) do
    case Client.start(url, self(), opts) do
      {:ok, pid} ->
        {:ok, {pid, Process.monitor(pid)}}

      {:error, reason} ->
        Logger.error("EventSub: could not connect: #{inspect(reason)}")
        :error
    end
  end

  defp schedule_reconnect(state) do
    Process.send_after(self(), :connect, state.backoff)
    %{state | backoff: min(state.backoff * 2, @max_backoff)}
  end
end
