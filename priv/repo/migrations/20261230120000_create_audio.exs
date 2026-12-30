defmodule TwitchTools.Repo.Migrations.CreateAudio do
  use Ecto.Migration

  def change do
    create table(:audio_outputs, primary_key: false) do
      add :device_id, :string, primary_key: true
      add :name, :string, null: false
      add :label, :string
      add :enabled, :boolean, null: false, default: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:audio_outputs, [:label])

    create table(:audio_settings, primary_key: false) do
      add :id, :integer, primary_key: true
      add :base_volume, :integer, null: false, default: 100

      timestamps(type: :utc_datetime)
    end

    create constraint(:audio_settings, :base_volume_range,
             check: "base_volume BETWEEN 0 AND 200"
           )
  end
end
