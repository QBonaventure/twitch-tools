defmodule TwitchService.Games.Stream do
  @moduledoc """
  Knows whether the stream is live and tells the games when that changes.
  Temporary effects end with the stream.
  """
  use GenServer

  alias TwitchService.Games
  alias TwitchService.Games.{Server, Twitch}

  # How often Twitch is asked (catches missed events).
  @poll 60
  # Get Streams lags behind stream.online/offline, so trust the event for a while.
  @event_grace 180
  @retry 30


  #############################################################################
  ### TEMPORARY FUNCTIONS #####################################################
  #############################################################################

  def mock_stream_live(true) do
    TwitchService.Games.Stream.set(true)
    :sys.replace_state(TwitchService.Games.Stream, fn state ->
      %{state | trust_until: System.monotonic_time(:second) + 3600}
    end)
  end

  def mock_stream_live(false) do
    TwitchService.Games.Stream.set(false)
  end


  def start_link(_opts), do: GenServer.start_link(__MODULE__, nil, name: __MODULE__)

  @doc "Called on `stream.online` (true) and `stream.offline` (false)."
  def set(live?), do: GenServer.cast(__MODULE__, {:set, live?})

  def live?, do: GenServer.call(__MODULE__, :live?, 15_000)

  @impl true
  def init(_) do
    send(self(), :poll)
    # monotonic time can be negative: "no event yet" is nil, not 0
    {:ok, %{live: nil, trust_until: nil}}
  end

  @impl true
  def handle_call(:live?, _from, state), do: {:reply, state.live, state}

  @impl true
  def handle_cast({:set, live?}, state) do
    {:noreply, change(%{state | trust_until: now() + @event_grace}, live?)}
  end

  @impl true
  def handle_info(:poll, state) do
    {state, delay} =
      cond do
        state.trust_until != nil and now() < state.trust_until ->
          {state, state.trust_until - now()}

        true ->
          case Twitch.live?() do
            {:ok, live?} -> {change(state, live?), @poll}
            _ -> {state, @retry}
          end
      end

    Process.send_after(self(), :poll, delay * 1_000)
    {:noreply, state}
  end

  defp change(%{live: live?} = state, live?), do: state

  defp change(state, live?) do
    if live? == false, do: Games.clear_effects()
    Enum.each(Games.modules(), &Server.live(&1.meta().key, live?))
    %{state | live: live?}
  end

  defp now, do: System.monotonic_time(:second)
end
