defmodule TwitchService.Repo.Migrations.CreateChatMessages do
  use Ecto.Migration

  def change do
    create table(:chat_messages) do
      add :twitch_message_id, :string, null: false
      add :broadcaster_id, :string, null: false
      add :chatter_id, :string, null: false
      add :chatter_login, :string, null: false
      add :chatter_name, :string, null: false
      add :color, :string
      add :text, :text, null: false

      # Structured data kept so the HTML can be re-rendered any way later
      # (emotes, mentions, cheermotes, badges, replies).
      add :fragments, {:array, :map}, null: false, default: []
      add :badges, {:array, :map}, null: false, default: []
      add :message_type, :string, null: false, default: "text"
      add :reply, :map
      add :cheer, :map
      add :reward_id, :string

      # Full original event: lets you backfill new columns later without data loss.
      add :raw, :map

      add :received_at, :utc_datetime_usec, null: false
      timestamps(updated_at: false, type: :utc_datetime_usec)
    end

    create unique_index(:chat_messages, [:twitch_message_id])
    create index(:chat_messages, [:broadcaster_id, :received_at])
    create index(:chat_messages, [:chatter_id])
  end
end