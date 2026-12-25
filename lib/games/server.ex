defmodule TwitchService.Games.Server do
  @moduledoc """
  Runs one game. Redemptions are handled one at a time.

  It keeps the reward on Twitch in line with the game: created when the game is
  first enabled, hidden while it is disabled (or offline for a live only game),
  and pending redemptions of a disabled game are refunded.
  """
  use GenServer
  require Logger

  alias TwitchService.Games
  alias TwitchService.Games.Twitch

  @tick_ms 1_000
  @retry_after 30

  def child_spec(module) do
    %{id: {__MODULE__, module}, start: {__MODULE__, :start_link, [module]}}
  end

  def start_link(module) do
    GenServer.start_link(__MODULE__, module, name: via(module.meta().key))
  end

  defp via(key), do: {:via, Registry, {Games.Registry, key}}

  def redeem(key, event), do: GenServer.cast(via(key), {:redeem, event})
  def live(key, live?), do: GenServer.cast(via(key), {:live, live?})
  def reload(key), do: GenServer.call(via(key), :reload, 30_000)
  def info(key), do: GenServer.call(via(key), :info, 15_000)
  def status(key), do: GenServer.call(via(key), :status, 15_000)
  def action(key, name), do: GenServer.call(via(key), {:action, name}, 30_000)

  def apply_effect(key, name, amount, viewer) do
    GenServer.call(via(key), {:effect, name, amount, viewer}, 30_000)
  end

  ## Callbacks

  @impl true
  def init(module), do: {:ok, %{module: module}, {:continue, :load}}

  @impl true
  def handle_continue(:load, %{module: module}) do
    settings = Games.settings(module)

    state = %{
      module: module,
      key: module.meta().key,
      settings: settings,
      enabled: Games.enabled?(module),
      game: module.init(settings),
      live: Games.Stream.live?(),
      last_at: now(),
      pushed: nil,
      swept?: false,
      next_retry: nil,
      error: nil
    }

    send(self(), :tick)
    {:noreply, state}
  end

  @impl true
  def handle_call(:reload, _from, state) do
    state = advance(state)
    enabled = Games.enabled?(state.module)
    settings = Games.settings(state.module)

    game =
      if settings.cost != state.settings.cost and
           List.keymember?(state.module.actions(), "reset_price", 0) do
        state.module.action("reset_price", state.game, ctx(%{state | settings: settings}))
      else
        state.game
      end

    state = %{
      state
      | game: game,
        settings: settings,
        enabled: enabled,
        # refund again what is pending when the game gets disabled
        swept?: state.swept? and enabled == state.enabled,
        next_retry: nil
    }

    {:reply, :ok, sync(state)}
  end

  def handle_call(:info, _from, state) do
    {:reply, state.module.info(state.game), state}
  end

  def handle_call(:status, _from, state) do
    status = %{
      enabled: state.enabled,
      live: state.live,
      reward_id: Games.setting(state.key).reward_id,
      error: state.error
    }

    {:reply, status, state}
  end

  def handle_call({:effect, name, amount, viewer}, _from, state) do
    game = state.module.apply_effect(name, amount, viewer, state.game)
    {:reply, :ok, %{state | game: game}}
  end

  def handle_call({:action, name}, _from, state) do
    game = state.module.action(name, state.game, ctx(state, true))
    {:reply, :ok, sync(%{state | game: game, next_retry: nil})}
  end

  @impl true
  def handle_cast({:live, live?}, state) do
    # count the time up to now with the previous status, then switch
    state = advance(state)
    {:noreply, sync(%{state | live: live?})}
  end

  def handle_cast({:redeem, event}, state) do
    state = advance(state)
    reward_id = get_in(event, ["reward", "id"])

    if reward_id && reward_id == Games.setting(state.key).reward_id do
      {:noreply, handle_redemption(state, reward_id, event)}
    else
      {:noreply, state}
    end
  end

  def handle_cast({:mock_redeem, event}, state) do
    state = advance(state)

    if state.module.check(event, state.game, ctx(state)) == :refund do
      Logger.info("#{state.key}: mock redemption would be refunded")
      {:noreply, state}
    else
      {game, outcome} = state.module.redeemed(event, state.game, ctx(state, true))
      Games.record(state.key, event["user_id"], event["user_name"], outcome)
      {:noreply, sync(%{state | game: game})}
    end
  end

  @impl true
  def handle_info(:tick, state) do
    state = state |> advance() |> sync()
    Process.send_after(self(), :tick, @tick_ms)
    {:noreply, state}
  end

  def handle_info(_other, state), do: {:noreply, state}

  ## Redemptions

  defp handle_redemption(state, reward_id, %{"id" => id} = event) do
    offline? = state.settings.live_only and state.live == false

    if not state.enabled or offline? or
         state.module.check(event, state.game, ctx(state)) == :refund do
      Twitch.set_redemption_status(reward_id, id, "CANCELED")
      state
    else
      # Fulfil first: Twitch refuses if this redemption was already handled
      # or refunded, so nobody is served twice for one payment.
      case Twitch.set_redemption_status(reward_id, id, "FULFILLED") do
        {:ok, _} ->
          # a redemption of a live only game proves the stream is live
          live = if state.live == nil and state.settings.live_only, do: true, else: state.live
          state = %{state | live: live}

          {game, outcome} = state.module.redeemed(event, state.game, ctx(state))
          Games.record(state.key, event["user_id"], event["user_name"], outcome)
          sync(%{state | game: game})

        {:error, _} ->
          state
      end
    end
  end

  ## Time

  defp now, do: System.monotonic_time(:second)

  defp advance(state) do
    now = now()
    elapsed = now - state.last_at
    state = %{state | last_at: now}

    if state.enabled and elapsed > 0 do
      %{state | game: state.module.tick(elapsed, state.game, ctx(state))}
    else
      state
    end
  end

  defp ctx(state, test? \\ false) do
    %{live: state.live, settings: state.settings, test?: test?}
  end

  ## Reward

  defp sync(%{live: nil} = state), do: state

  defp sync(state) do
    if state.next_retry && now() < state.next_retry do
      state
    else
      with {:ok, reward_id} <- ensure_reward(state),
           {:ok, state} <- refund_pending(state, reward_id),
           {:ok, state} <- push(state, reward_id) do
        %{state | next_retry: nil, error: nil}
      else
        {:error, reason} ->
          Logger.warning("#{state.key}: reward not synced (#{inspect(reason)}), will retry")
          %{state | next_retry: now() + @retry_after, error: inspect(reason)}
      end
    end
  end

  # A disabled game without a reward does not need one.
  defp ensure_reward(state) do
    case Games.setting(state.key).reward_id do
      nil when state.enabled -> find_or_create_reward(state)
      reward_id -> {:ok, reward_id}
    end
  end

  defp find_or_create_reward(state) do
    title = state.settings.title

    with {:ok, rewards} <- Twitch.manageable_rewards(),
         {:ok, reward} <- find_or_create(rewards, title, state) do
      Games.set_reward_id(state.key, reward["id"])
      {:ok, reward["id"]}
    end
  end

  defp find_or_create(rewards, title, state) do
    case Enum.find(rewards, &(&1["title"] == title)) do
      nil ->
        reward = state.module.reward(state.game, ctx(state))

        Twitch.create_reward(%{
          title: title,
          cost: reward.cost,
          prompt: reward.prompt,
          is_enabled: false,
          # redemptions stay pending, so the app can accept or refund them
          should_redemptions_skip_request_queue: false
        })

      reward ->
        {:ok, reward}
    end
  end

  # Once at start, and once when disabled.
  defp refund_pending(state, nil), do: {:ok, state}
  defp refund_pending(%{swept?: true} = state, _reward_id), do: {:ok, state}

  defp refund_pending(state, reward_id) do
    case Twitch.pending_redemptions(reward_id) do
      {:ok, pending} ->
        Enum.each(pending, &Twitch.set_redemption_status(reward_id, &1["id"], "CANCELED"))
        {:ok, %{state | swept?: true}}

      {:error, {:api_error, 404}} ->
        forget_reward(state)

      error ->
        error
    end
  end

  # Deleted on Twitch: a new one is created at the next attempt.
  defp forget_reward(state) do
    Games.set_reward_id(state.key, nil)
    {:error, :reward_gone}
  end

  defp push(state, nil), do: {:ok, state}

  defp push(state, reward_id) do
    desired = desired(state)

    if {reward_id, desired} == state.pushed do
      {:ok, state}
    else
      case Twitch.update_reward(reward_id, desired) do
        {:ok, _} ->
          {:ok, %{state | pushed: {reward_id, desired}}}

        {:error, {:api_error, 404}} ->
          forget_reward(state)

        error ->
          error
      end
    end
  end

  defp desired(%{enabled: false}), do: %{is_enabled: false}

  defp desired(%{settings: settings} = state) do
    reward = state.module.reward(state.game, ctx(state))

    %{
      title: settings.title,
      cost: reward.cost,
      prompt: String.slice(reward.prompt, 0, 200),
      is_enabled: not settings.live_only or state.live == true,
      is_paused: reward.paused
    }
    |> limit(:is_global_cooldown_enabled, :global_cooldown_seconds, settings.global_cooldown_seconds)
    |> limit(:is_max_per_stream_enabled, :max_per_stream, settings.max_per_stream)
    |> limit(
      :is_max_per_user_per_stream_enabled,
      :max_per_user_per_stream,
      settings.max_per_user_per_stream
    )
  end

  defp limit(attrs, flag, _field, 0), do: Map.put(attrs, flag, false)
  defp limit(attrs, flag, field, value), do: Map.merge(attrs, %{flag => true, field => value})


  def mock_redeem(key, user_id \\ nil, name \\ "Testeur") do
    user_id = user_id || TwitchService.OAuth.config()[:broadcaster_id]

    event = %{
      "user_id" => user_id,
      "user_login" => String.downcase(name),
      "user_name" => name
    }

    GenServer.cast(via(key), {:mock_redeem, event})
  end



end
