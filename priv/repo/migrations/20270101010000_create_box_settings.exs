defmodule TwitchTools.Repo.Migrations.CreateBoxSettings do
  use Ecto.Migration

  def change do
    create table(:box_settings, primary_key: false) do
      add :key, :string, primary_key: true
      add :data, :map, null: false
    end
  end
end
