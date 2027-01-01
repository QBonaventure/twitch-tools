defmodule TwitchTools.Repo.Migrations.CreateDashboard do
  use Ecto.Migration

  def change do
    create table(:dashboard_layouts) do
      add :name, :string, null: false
      add :tree, :map, null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:dashboard_layouts, [:name])

    create table(:stream_events) do
      add :kind, :string, null: false
      add :user_name, :string, null: false
      add :detail, :string, null: false

      timestamps(updated_at: false, type: :utc_datetime_usec)
    end
  end
end
