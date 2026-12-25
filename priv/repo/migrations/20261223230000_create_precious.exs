defmodule TwitchTools.Repo.Migrations.CreatePrecious do
  use Ecto.Migration

  def change do
    create table(:precious_state) do
      add :reward_id, :string
      add :owner_id, :string
      add :owner_login, :string
      add :owner_name, :string
      add :streak, :integer, null: false, default: 0
      add :cost, :integer, null: false
      add :cooldown_remaining, :integer, null: false, default: 0
      add :seconds_to_point, :integer, null: false, default: 0

      timestamps(type: :utc_datetime_usec)
    end

    create table(:precious_scores) do
      # first day of the month, in Europe/Paris time
      add :month, :date, null: false
      add :user_id, :string, null: false
      add :user_login, :string, null: false
      add :user_name, :string, null: false
      add :points, :decimal, precision: 12, scale: 2, null: false, default: 0

      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:precious_scores, [:month, :user_id])
  end
end
