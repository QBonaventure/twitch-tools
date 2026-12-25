defmodule TwitchService.Precious.State do
  @moduledoc "The single row holding who owns the precious, so it survives restarts."
  use Ecto.Schema

  schema "precious_state" do
    field :reward_id, :string
    field :owner_id, :string
    field :owner_login, :string
    field :owner_name, :string
    field :streak, :integer, default: 0
    field :cost, :integer
    field :cooldown_remaining, :integer, default: 0
    field :seconds_to_point, :integer, default: 0

    timestamps(type: :utc_datetime_usec)
  end
end
