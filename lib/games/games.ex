defmodule TwitchService.Games do
  @moduledoc "Entry point of the games: the list, their settings, effects and history."
  import Ecto.Query

  alias TwitchTools.Repo
  alias TwitchService.Games.{Effect, Redemption, Server, Setting}

  @default_modules [TwitchService.Precious.Game, TwitchService.Lilith.Game]

  # Settings every reward game has. 0 means "no limit".
  @common [
    {:title, "Reward title", :string},
    {:description, "Reward description", :text},
    {:cost, "Price", :integer},
    {:live_only, "Only while live", :boolean},
    {:global_cooldown_seconds, "Global cooldown (seconds, 0 = off)", :integer},
    {:max_per_stream, "Max redemptions per stream (0 = no limit)", :integer},
    {:max_per_user_per_stream, "Max per viewer per stream (0 = no limit)", :integer}
  ]

  def modules, do: Application.get_env(:twitch_tools, :games, @default_modules)
  def common_fields, do: @common
  def module(key), do: Enum.find(modules(), &(&1.meta().key == key))

  ## Settings

  def setting(key), do: Repo.get(Setting, key) || %Setting{key: key, values: %{}}

  def enabled?(module) do
    case setting(module.meta().key).enabled do
      nil -> module.meta().enabled
      value -> value
    end
  end

  @doc "Code defaults, overridden by what was saved from the dashboard."
  def settings(module) do
    saved = setting(module.meta().key).values

    Map.new(module.defaults(), fn {name, default} ->
      {name, Map.get(saved, Atom.to_string(name), default)}
    end)
  end

  def set_enabled(key, enabled?) do
    put_setting(key, enabled: enabled?)
    Server.reload(key)
  end

  def set_reward_id(key, reward_id), do: put_setting(key, reward_id: reward_id)

  @doc "Saves the dashboard form (string keys and values)."
  def save_settings(module, params) do
    key = module.meta().key

    with {:ok, values} <- cast(@common ++ module.fields(), params),
         merged = Map.merge(settings(module), atomize(module, values)),
         :ok <- validate_common(merged),
         :ok <- module.validate(merged) do
      put_setting(key, values: Map.merge(setting(key).values, values))
      Server.reload(key)
      :ok
    end
  end

  defp atomize(module, values) do
    for {name, _} <- module.defaults(), Map.has_key?(values, Atom.to_string(name)), into: %{} do
      {name, values[Atom.to_string(name)]}
    end
  end

  defp put_setting(key, changes) do
    setting(key)
    |> Ecto.Changeset.change(changes)
    |> Repo.insert_or_update!()
  end

  defp cast(fields, params) do
    Enum.reduce_while(fields, {:ok, %{}}, fn {name, label, type}, {:ok, acc} ->
      name = Atom.to_string(name)

      case cast_value(type, params[name]) do
        :skip -> {:cont, {:ok, acc}}
        {:ok, value} -> {:cont, {:ok, Map.put(acc, name, value)}}
        :error -> {:halt, {:error, "#{label}: invalid value"}}
      end
    end)
  end

  defp cast_value(_type, nil), do: :skip
  defp cast_value(:boolean, value), do: {:ok, value == "true"}

  defp cast_value(:integer, value) do
    case Integer.parse(String.trim(value)) do
      {number, ""} when number >= 0 -> {:ok, number}
      _ -> :error
    end
  end

  defp cast_value(_text, value), do: {:ok, String.trim(value)}

  defp validate_common(settings) do
    cond do
      settings.title == "" or String.length(settings.title) > 45 ->
        {:error, "The title needs 1 to 45 characters"}

      settings.cost < 1 ->
        {:error, "The price must be at least 1"}

      true ->
        :ok
    end
  end

  ## Events

  def redeem(event), do: Enum.each(modules(), &Server.redeem(&1.meta().key, event))

  def info(key), do: Server.info(key)

  def command?(%{command: {name, _}}), do: Enum.any?(modules(), &(name in &1.commands()))
  def command?(_msg), do: false

  def command(%{command: {name, _}} = msg) do
    for module <- modules(), name in module.commands(), enabled?(module), do: module.command(msg)
  end

  ## Effects

  @doc ~S(`"precious.add_points"` -> `{:ok, module, "add_points", :instant}`)
  def effect(id) do
    with [key, name] <- String.split(id, ".", parts: 2),
         module when module != nil <- module(key),
         kind when kind != nil <- module.effects()[name] do
      {:ok, module, name, kind}
    else
      _ -> :error
    end
  end

  @doc """
  Triggers an effect of another (or the same) game. `source` is the key of the
  calling game: a game cannot apply an instant effect to itself.
  """
  def apply_effect(id, amount, duration, viewer, source) do
    with {:ok, module, name, kind} <- effect(id),
         key = module.meta().key,
         true <- enabled?(module) do
      case kind do
        :temporary ->
          Repo.insert!(%Effect{
            game: key,
            name: name,
            amount: amount,
            expires_at: DateTime.add(DateTime.utc_now(), duration, :second)
          })

          :ok

        :instant when key != source ->
          Server.apply_effect(key, name, amount, viewer)

        :instant ->
          :error
      end
    else
      _ -> :error
    end
  end

  @doc "Sum of the active temporary effects."
  def modifier(key, name) do
    now = DateTime.utc_now()

    from(e in Effect, where: e.game == ^key and e.name == ^name and e.expires_at > ^now)
    |> Repo.aggregate(:sum, :amount) || 0
  end

  def clear_effects, do: Repo.delete_all(Effect)

  ## History

  def record(key, user_id, user_name, outcome) do
    Repo.insert!(%Redemption{game: key, user_id: user_id, user_name: user_name, outcome: outcome})
  end

  def recent(key, limit \\ 20) do
    Repo.all(from r in Redemption, where: r.game == ^key, order_by: [desc: r.id], limit: ^limit)
  end

  @doc "Per viewer: how many redemptions, and the last one."
  def viewers(key, limit \\ 50) do
    Repo.all(
      from r in Redemption,
        where: r.game == ^key,
        group_by: r.user_id,
        order_by: [desc: count(r.id)],
        limit: ^limit,
        select: %{name: max(r.user_name), count: count(r.id), last: max(r.inserted_at)}
    )
  end
end
