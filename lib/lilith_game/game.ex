defmodule TwitchService.Lilith.Game do
  @moduledoc """
  Offering to Lilith: a redemption with a hidden, random outcome.

  Each category has a weight (they need not add up to 100). Whispers are one
  sentence per line. The other lists use one event per line:

      effect | amount | seconds | message

  `effect` is `say` (chat only) or an effect published by a game, such as
  `precious.add_points`. `seconds` is only used by temporary effects. `{user}`
  is replaced in messages.
  """
  use TwitchService.Games.Game

  alias TwitchService.Games
  alias TwitchService.Games.Twitch
  alias TwitchService.Helix.Whispers
  alias TwitchService.Helix.Chat

  @key "lilith"
  @categories ~w(nothing whisper stream redeemer legendary)

  @impl true
  def meta, do: %{key: @key, name: "Offering to Lilith", enabled: false}

  @impl true
  def defaults do
    %{
      title: "Offrande à Lilith",
      description: "Personne ne sait ce que Lilith fera de votre offrande...",
      cost: 100,
      live_only: true,
      global_cooldown_seconds: 0,
      max_per_stream: 0,
      max_per_user_per_stream: 0,
      weight_nothing: 50,
      weight_whisper: 30,
      weight_stream: 15,
      weight_redeemer: 4,
      weight_legendary: 1,
      nothing_message: "",
      whispers: "[PLACEHOLDER] Lilith murmure ton nom.\n[PLACEHOLDER] Lilith t'observe.",
      stream_events: """
      lilith.price | 50 | 300 | [PLACEHOLDER] Lilith devient plus exigeante, {user}.
      precious.price | 10 | 300 | [PLACEHOLDER] Le précieux coûte plus cher pour un temps.\
      """,
      redeemer_events: """
      precious.add_points | 5 | | [PLACEHOLDER] Lilith bénit {user} : +5 points.
      precious.add_points | -5 | | [PLACEHOLDER] Lilith maudit {user} : -5 points.\
      """,
      legendary_events:
        "precious.add_points | 50 | | [PLACEHOLDER] LÉGENDAIRE ! {user} gagne 50 points."
    }
  end

  @impl true
  def fields do
    [
      {:weight_nothing, "Weight: nothing", :integer},
      {:weight_whisper, "Weight: whisper", :integer},
      {:weight_stream, "Weight: stream event", :integer},
      {:weight_redeemer, "Weight: redeemer event", :integer},
      {:weight_legendary, "Weight: legendary", :integer},
      {:nothing_message, "Message when nothing happens (empty = silent)", :text},
      {:whispers, "Whispers (one per line)", :lines},
      {:stream_events, "Stream events (effect | amount | seconds | message)", :lines},
      {:redeemer_events, "Redeemer events", :lines},
      {:legendary_events, "Legendary events", :lines}
    ]
  end

  @impl true
  def validate(settings) do
    lists = [settings.stream_events, settings.redeemer_events, settings.legendary_events]
    bad = lists |> Enum.flat_map(&lines/1) |> Enum.find(&(parse(&1) == :error))

    cond do
      bad -> {:error, "Invalid event line: #{bad}"}
      Enum.all?(@categories, &(weight(settings, &1) == 0)) -> {:error, "All weights are 0"}
      true -> :ok
    end
  end

  @impl true
  def init(_settings), do: nil

  @impl true
  def reward(_state, %{settings: settings}) do
    %{
      cost: max(settings.cost + Games.modifier(@key, "price"), 1),
      prompt: settings.description,
      paused: false
    }
  end

  @impl true
  def check(_event, _state, _ctx), do: :ok

  @impl true
  def redeemed(event, state, %{settings: settings}) do
    viewer = %{id: event["user_id"], login: event["user_login"], name: event["user_name"]}
    {state, run(draw(settings), viewer, settings)}
  end

  @impl true
  def effects, do: %{"price" => :temporary}

  # Test buttons: play one category on the broadcaster's own account.
  @impl true
  def actions, do: Enum.map(@categories, &{&1, "Test: #{&1}"})

  @impl true
  def action(category, state, %{settings: settings}) when category in @categories do
    config = TwitchService.OAuth.config()
    viewer = %{id: config[:broadcaster_id], login: "test", name: "Test"}
    run(category, viewer, settings)
    state
  end

  defp weight(settings, category) do
    Map.fetch!(settings, String.to_existing_atom("weight_" <> category))
  end

  defp draw(settings) do
    total = @categories |> Enum.map(&weight(settings, &1)) |> Enum.sum()

    Enum.reduce_while(@categories, :rand.uniform(total), fn category, roll ->
      weight = weight(settings, category)
      if roll <= weight, do: {:halt, category}, else: {:cont, roll - weight}
    end)
  end

  defp run("nothing", viewer, settings) do
    if settings.nothing_message != "", do: say(settings.nothing_message, viewer)
    "nothing"
  end

  defp run("whisper", viewer, settings) do
    case lines(settings.whispers) do
      [] ->
        "nothing"

      sentences ->
        sentence = Enum.random(sentences)

        case Whispers.whisper(viewer.id, fill(sentence, viewer)) do
          {:ok, _} -> "whisper: #{sentence}"
          # refused (blocked, limit reached, ...): say it in chat instead
          {:error, er} ->
            say("@#{viewer.name} #{sentence}", viewer) && "chat: #{sentence}"
            IO.debug(er)
        end
    end
  end

  defp run(category, viewer, settings) do
    list =
      case category do
        "stream" -> settings.stream_events
        "redeemer" -> settings.redeemer_events
        "legendary" -> settings.legendary_events
      end

    # events of disabled or removed games are left out of the draw
    case list |> lines() |> Enum.map(&parse/1) |> Enum.filter(&available?/1) do
      [] ->
        "nothing"

      events ->
        {:ok, effect, amount, seconds, message} = Enum.random(events)

        applied =
          effect == "say" or
            Games.apply_effect(effect, amount, seconds, viewer, @key) == :ok

        if applied do
          if message != "", do: say(message, viewer)
          "#{category}: #{effect} #{amount}"
        else
          "nothing"
        end
    end
  end

  defp say(message, viewer) do
    Chat.send_message(fill(message, viewer))
    true
  end

  defp fill(text, viewer), do: String.replace(text, "{user}", viewer.name)

  defp available?({:ok, "say", _, _, _}), do: true

  defp available?({:ok, effect, _, _, _}) do
    case Games.effect(effect) do
      {:ok, module, _, _} -> Games.enabled?(module)
      :error -> false
    end
  end

  defp available?(:error), do: false

  defp lines(text) do
    text |> String.split("\n") |> Enum.map(&String.trim/1) |> Enum.reject(&(&1 == ""))
  end

  defp parse(line) do
    with [effect, amount, seconds, message] <-
           line |> String.split("|", parts: 4) |> Enum.map(&String.trim/1),
         {:ok, amount} <- number(amount),
         {:ok, seconds} <- number(seconds),
         true <- valid?(effect, seconds) do
      {:ok, effect, amount, seconds, message}
    else
      _ -> :error
    end
  end

  defp number(""), do: {:ok, 0}

  defp number(text) do
    case Integer.parse(text) do
      {number, ""} -> {:ok, number}
      _ -> :error
    end
  end

  defp valid?("say", _seconds), do: true

  defp valid?(effect, seconds) do
    case Games.effect(effect) do
      {:ok, _, _, :temporary} -> seconds > 0
      {:ok, module, _, :instant} -> module.meta().key != @key
      :error -> false
    end
  end
end
