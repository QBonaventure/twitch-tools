defmodule TwitchService.Precious.Score do
  use Ecto.Schema

  schema "precious_scores" do
    field :month, :date
    field :user_id, :string
    field :user_login, :string
    field :user_name, :string
    field :points, :decimal

    timestamps(type: :utc_datetime_usec)
  end
end
