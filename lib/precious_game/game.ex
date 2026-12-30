defmodule TwitchService.Precious.Game do
  @moduledoc """
  The precious: whoever redeems it owns it and earns points for each live minute.

  Twitch's own cooldown cannot be frozen, so the cooldown is handled here: the
  reward stays paused until `cooldown_remaining` reaches 0. For a live only
  game it stands still while offline. Points are only earned while live.
  """
  use TwitchService.Games.Game

  alias TwitchTools.Repo
  alias TwitchService.Games
  alias TwitchService.Helix.Chat
  alias TwitchService.Precious.{Command, Config, Scores, State}

  @key "precious"

  @impl true
  def meta, do: %{key: @key, name: "Le Précieux", enabled: true}

  @impl true
  def defaults do
    %{
      title: Config.get(:reward_title),
      description: Config.get(:description_template),
      cost: Config.get(:base_cost),
      live_only: Config.get(:live_only),
      global_cooldown_seconds: 0,
      max_per_stream: 0,
      max_per_user_per_stream: 0,
      cost_step: Config.get(:cost_step),
      cooldown_seconds: Config.get(:cooldown_seconds),
      chat_message: Config.get(:chat_template)
    }
  end

  @impl true
  def fields do
    [
      {:cost_step, "Price increase after each redemption", :integer},
      {:cooldown_seconds, "Precious cooldown (seconds, frozen offline)", :integer},
      {:chat_message, "Chat message ({owner}, {cost})", :text}
    ]
  end

  @impl true
  def init(settings) do
    Repo.get(State, 1) || Repo.insert!(%State{id: 1, cost: settings.cost})
  end

  @impl true
  def reward(row, %{settings: settings}) do
    %{
      cost: price(row),
      prompt: fill(settings.description, row.owner_name || "Personne", price(row)),
      paused: row.cooldown_remaining > 0
    }
  end

  @impl true
  def check(_event, row, _ctx) do
    if row.cooldown_remaining > 0, do: :refund, else: :ok
  end

  @impl true
  def redeemed(event, row, %{settings: settings}) do
    same? = row.owner_id == event["user_id"]

    row =
      save(row,
        owner_id: event["user_id"],
        owner_login: event["user_login"],
        owner_name: event["user_name"],
        streak: if(same?, do: row.streak + 1, else: 1),
        cost: row.cost + settings.cost_step,
        cooldown_remaining: settings.cooldown_seconds,
        seconds_to_point: if(same?, do: row.seconds_to_point, else: 0)
      )

    TwitchService.Audio.play("canes_horn.wav", "Stream SFX", 40)
    Chat.send_message(fill(settings.chat_message, row.owner_name, price(row)))
    {row, "took the precious"}
  end

  @impl true
  def tick(elapsed, row, %{live: live, settings: settings}) do
    cooldown =
      if live == true or not settings.live_only,
        do: max(row.cooldown_remaining - elapsed, 0),
        else: row.cooldown_remaining

    seconds =
      if live == true and row.owner_id,
        do: award(row, row.seconds_to_point + elapsed),
        else: row.seconds_to_point

    save(row, cooldown_remaining: cooldown, seconds_to_point: seconds)
  end

  @impl true
  def commands, do: ["precieux", "précieux"]

  @impl true
  def command(msg), do: Command.run(msg)

  @impl true
  def effects, do: %{"add_points" => :instant, "price" => :temporary}

  @impl true
  def apply_effect("add_points", amount, viewer, row) do
    Scores.adjust(viewer, amount)
    row
  end

  @impl true
  def actions, do: [{"reset_price", "Reset the price"}]

  @impl true
  def action("reset_price", row, %{settings: settings}), do: save(row, cost: settings.cost)

  @impl true
  def info(row), do: Map.take(row, [:owner_id, :owner_name, :streak, :cost, :cooldown_remaining])

  # the stored price plus the temporary effects
  defp price(row), do: max(row.cost + Games.modifier(@key, "price"), 1)

  defp fill(text, owner, cost) do
    text |> String.replace("{owner}", owner) |> String.replace("{cost}", to_string(cost))
  end

  defp award(row, seconds) when seconds >= 60 do
    Scores.award_minute(row)
    award(row, seconds - 60)
  end

  defp award(_row, seconds), do: seconds

  defp save(row, changes) do
    row |> Ecto.Changeset.change(Map.new(changes)) |> Repo.update!()
  end
end
