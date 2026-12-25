defmodule TwitchTools.Repo.Migrations.CreateGameBase do
  use Ecto.Migration

  def up do
    create table(:game_settings, primary_key: false) do
      add :key, :string, primary_key: true
      # null: use the game's default
      add :enabled, :boolean
      add :reward_id, :string
      add :values, :map, null: false, default: %{}
      timestamps(type: :utc_datetime_usec)
    end

    create table(:game_redemptions) do
      add :game, :string, null: false
      add :user_id, :string, null: false
      add :user_name, :string, null: false
      add :outcome, :string
      timestamps(updated_at: false, type: :utc_datetime_usec)
    end

    create index(:game_redemptions, [:game, :user_id])

    create table(:game_effects) do
      add :game, :string, null: false
      add :name, :string, null: false
      add :amount, :integer, null: false
      add :expires_at, :utc_datetime_usec, null: false
      timestamps(updated_at: false, type: :utc_datetime_usec)
    end

    # keep using the reward Precious already created on Twitch
    execute """
    INSERT INTO game_settings (key, reward_id, "values", inserted_at, updated_at)
    SELECT 'precious', reward_id, '{}', now(), now()
    FROM precious_state WHERE reward_id IS NOT NULL LIMIT 1
    """
  end

  def down do
    drop table(:game_effects)
    drop table(:game_redemptions)
    drop table(:game_settings)
  end
end
