defmodule TwitchTools.Repo.Migrations.CreateQueues do
  use Ecto.Migration

  def change do
    create table(:queues) do
      add :name, :string, null: false
      add :priority, :integer, null: false, default: 0
      add :paused, :boolean, null: false, default: false
      add :max_at_once, :integer, null: false, default: 1
      # seconds; null: items never expire
      add :max_wait, :integer
      # seconds an item may run; null: no limit
      add :time_limit, :integer, default: 900
      add :group_items, :boolean, null: false, default: true

      timestamps(type: :utc_datetime)
    end

    create unique_index(:queues, [:name])

    create table(:queue_rules) do
      add :queue_id, references(:queues, on_delete: :delete_all), null: false
      add :other_id, references(:queues, on_delete: :delete_all), null: false
      # "exclusive": never at the same time. "holds": queue_id holds back other_id
      add :kind, :string, null: false
    end

    create unique_index(:queue_rules, [:queue_id, :other_id, :kind])

    create table(:queue_items) do
      add :queue_id, references(:queues, on_delete: :delete_all), null: false
      add :type, :string, null: false
      add :payload, :map, null: false, default: %{}
      add :group_key, :string
      add :count, :integer, null: false, default: 1
      add :status, :string, null: false, default: "waiting"
      add :error, :text
      add :queued_at, :utc_datetime_usec, null: false
      add :started_at, :utc_datetime_usec
      add :finished_at, :utc_datetime_usec
    end

    create index(:queue_items, [:queue_id, :status])

    execute(
      "INSERT INTO queues (name, inserted_at, updated_at) VALUES ('Main', now(), now())",
      "DELETE FROM queues WHERE name = 'Main'"
    )
  end
end
