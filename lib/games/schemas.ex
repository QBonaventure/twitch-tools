defmodule TwitchService.Games.Setting do
  @moduledoc false
  use Ecto.Schema

  @primary_key {:key, :string, autogenerate: false}
  schema "game_settings" do
    field :enabled, :boolean
    field :reward_id, :string
    field :values, :map, default: %{}
    timestamps(type: :utc_datetime_usec)
  end
end

defmodule TwitchService.Games.Redemption do
  @moduledoc false
  use Ecto.Schema

  schema "game_redemptions" do
    field :game, :string
    field :user_id, :string
    field :user_name, :string
    field :outcome, :string
    timestamps(updated_at: false, type: :utc_datetime_usec)
  end
end

defmodule TwitchService.Games.Effect do
  @moduledoc false
  use Ecto.Schema

  schema "game_effects" do
    field :game, :string
    field :name, :string
    field :amount, :integer
    field :expires_at, :utc_datetime_usec
    timestamps(updated_at: false, type: :utc_datetime_usec)
  end
end
