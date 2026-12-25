defmodule TwitchService.Precious.Game do
  @moduledoc """
  Runs the game. One process, so redemptions are handled one at a time.

  Time only counts while the stream is live: both the minute that earns points
  and the cooldown stand still otherwise. Time when the app is not running does
  not count either.

  Twitch's own cooldown cannot be frozen, so the cooldown is handled here: the
  reward stays paused until `cooldown_remaining` reaches 0.
  """
  use GenServer
  require Logger

  alias TwitchTools.Repo
  alias TwitchService.Precious.{Api, Config, Scores, State}

  # How often Twitch is asked whether the stream is live (catches missed events).
  @live_poll 60
  # Get Streams lags behind stream.online/offline, so trust the event for a while.
  @event_grace 180
  @retry_after 30

  @require_live true

  def start_link(opts \\ []) do
    GenServer.start_link(__MODULE__, opts, name: Keyword.get(opts, :name, __MODULE__))
  end

  @doc "A `channel.channel_points_custom_reward_redemption.add` event."
  def redeem(server \\ __MODULE__, event), do: GenServer.cast(server, {:redeem, event})

  @doc "Called on `stream.online` (true) and `stream.offline` (false)."
  def stream(server \\ __MODULE__, live?), do: GenServer.cast(server, {:stream, live?})

  @doc "Current owner, cost, cooldown and live status."
  def status(server \\ __MODULE__), do: GenServer.call(server, :status, 15_000)

  ## Callbacks

  @impl true
  def init(opts) do
    state = %{
      row: nil,
      live: nil,
      last_at: now(opts),
      clock: opts,
      next_poll: nil,
      next_retry: nil,
      pushed: nil,
      swept?: false
    }

    {:ok, state, {:continue, :load}}
  end

  @impl true
  def handle_continue(:load, state) do
    row =
      Repo.get(State, 1) ||
        Repo.insert!(%State{id: 1, cost: Config.get(:base_cost)})

    if Config.get(:autostart), do: send(self(), :tick)
    {:noreply, %{state | row: row}}
  end

  @impl true
  def handle_call(:status, _from, state) do
    info =
      state.row
      |> Map.take([:owner_id, :owner_name, :streak, :cost, :cooldown_remaining, :reward_id])
      |> Map.put(:live, state.live)

    {:reply, info, state}
  end

  @impl true
  def handle_cast({:stream, live?}, state) do
    # count the time up to now with the previous status, then switch
    state = advance(state)
    state = %{state | live: live?, next_poll: now(state.clock) + @event_grace}
    {:noreply, sync(state)}
  end

  def handle_cast({:redeem, event}, state) do
    state = advance(state) |> IO.inspect
    reward_id = get_in(event, ["reward", "id"])

    state =
      if reward_id && reward_id == state.row.reward_id do
        handle_redemption(state, event)
      else
        state
      end

    {:noreply, state}
  end

  @impl true
  def handle_info(:tick, state) do
    state = step(state)
    Process.send_after(self(), :tick, Config.get(:tick_ms))
    {:noreply, state}
  end

  # Lets tests drive time by hand.
  def handle_info(:step, state), do: {:noreply, step(state)}
  def handle_info(_other, state), do: {:noreply, state}

  ## Time

  defp step(state), do: state |> poll_live() |> advance() |> sync()

  defp now(opts) do
    case opts[:clock] do
      nil -> System.monotonic_time(:second)
      clock -> clock.()
    end
  end

  # Applies the seconds elapsed since the last call, only if the stream is live.
  defp advance(state) do
    now = now(state.clock)
    elapsed = now - state.last_at
    state = %{state | last_at: now}

    if state.live == true and elapsed > 0 do
      row = state.row
      cooldown = max(row.cooldown_remaining - elapsed, 0)

      seconds =
        if row.owner_id, do: award(row, row.seconds_to_point + elapsed), else: 0

      save(state, cooldown_remaining: cooldown, seconds_to_point: seconds)
    else
      state
    end
  end

  defp award(row, seconds) when seconds >= 60 do
    Scores.award_minute(row)
    award(row, seconds - 60)
  end

  defp award(_row, seconds), do: seconds

  defp save(state, changes) do
    row = state.row |> Ecto.Changeset.change(Map.new(changes)) |> Repo.update!()
    %{state | row: row}
  end

  ## Twitch

  defp poll_live(state) do
    now = now(state.clock)

    if state.next_poll == nil or now >= state.next_poll do
      case Api.live?() do
        {:ok, live?} ->
          state = advance(state)
          %{state | live: live?, next_poll: now + @live_poll}

        {:error, _} ->
          %{state | next_poll: now + @retry_after}
      end
    else
      state
    end
  end

  # Makes the reward on Twitch match the game. Does nothing when it already does.
  defp sync(%{live: nil} = state), do: state

  defp sync(state) do
    if state.next_retry && now(state.clock) < state.next_retry do
      state
    else
      with {:ok, state} <- ensure_reward(state),
           {:ok, state} <- refund_pending(state),
           {:ok, state} <- push(state) do
        %{state | next_retry: nil}
      else
        {:error, reason, state} ->
          Logger.warning("Precious: reward not synced (#{inspect(reason)}), will retry")
          %{state | next_retry: now(state.clock) + @retry_after}
      end
    end
  end

  defp ensure_reward(state) do
    wanted = Config.get(:reward_id)

    cond do
      wanted && state.row.reward_id != wanted -> {:ok, save(state, reward_id: wanted)}
      state.row.reward_id -> {:ok, state}
      true -> find_or_create_reward(state)
    end
  end

  defp find_or_create_reward(state) do
    title = Config.get(:reward_title)

    with {:ok, rewards} <- Api.manageable_rewards(),
         {:ok, reward} <- find_or_create(rewards, title, state) do
      Logger.info("Precious: using reward #{reward["id"]}")
      {:ok, save(%{state | pushed: nil}, reward_id: reward["id"])}
    else
      {:error, reason} -> {:error, reason, state}
    end
  end

  defp find_or_create(rewards, title, state) do
    case Enum.find(rewards, &(&1["title"] == title)) do
      nil ->
        Api.create_reward(%{
          title: title,
          cost: state.row.cost,
          prompt: description(state.row),
          is_enabled: false,
          # redemptions stay pending, so the app can accept or refund them
          should_redemptions_skip_request_queue: false
        })

      reward ->
        {:ok, reward}
    end
  end

  # Redemptions made while the app was not running are refunded, once, at start.
  defp refund_pending(%{swept?: true} = state), do: {:ok, state}

  defp refund_pending(state) do
    case Api.pending_redemptions(state.row.reward_id) do
      {:ok, pending} ->
        Enum.each(pending, &refund(state, &1["id"]))
        {:ok, %{state | swept?: true}}

      {:error, reason} ->
        {:error, reason, state}
    end
  end

  defp push(state) do
    desired = %{
      cost: state.row.cost,
      prompt: description(state.row),
      is_enabled: state.live,
      is_paused: state.row.cooldown_remaining > 0,
      is_global_cooldown_enabled: false
    }

    if desired == state.pushed do
      {:ok, state}
    else
      case Api.update_reward(state.row.reward_id, desired) do
        {:ok, _} ->
          {:ok, %{state | pushed: desired}}

        {:error, {:api_error, 404}} ->
          # deleted on Twitch: create a new one at the next attempt
          {:error, :reward_gone, save(state, reward_id: nil)}

        {:error, reason} ->
          {:error, reason, state}
      end
    end
  end

  defp description(row) do
    :description_template
    |> Config.render(owner: row.owner_name || "Personne", cost: row.cost)
    |> String.slice(0, 200)
  end

  ## Redemptions

  defp handle_redemption(state, %{"id" => redemption_id} = event) do
    cond do
      (@require_live and state.live == false) or state.row.cooldown_remaining > 0 ->
        IO.inspect "disabled"
        refund(state, redemption_id)
        state

      true ->
        IO.inspect "enabled"
        # Fulfil first: Twitch refuses if this redemption was already handled
        # or refunded, so nobody gets the precious twice for one payment.
        case Api.set_redemption_status(state.row.reward_id, redemption_id, "FULFILLED") do
          {:ok, _} -> claim(state, event)
          {:error, _} -> state
        end
    end
  end

  defp claim(state, event) do
    same? = state.row.owner_id == event["user_id"]

    state =
      save(state,
        owner_id: event["user_id"],
        owner_login: event["user_login"],
        owner_name: event["user_name"],
        streak: if(same?, do: state.row.streak + 1, else: 1),
        cost: state.row.cost + Config.get(:cost_step),
        cooldown_remaining: Config.get(:cooldown_seconds),
        seconds_to_point: if(same?, do: state.row.seconds_to_point, else: 0)
      )

    # a redemption can only happen while live
    state = sync(%{state | live: true})

    message = Config.render(:chat_template, owner: state.row.owner_name, cost: state.row.cost)
    Api.send_chat(message)
    state
  end

  defp refund(state, redemption_id) do
    Api.set_redemption_status(state.row.reward_id, redemption_id, "CANCELED")
  end
end
