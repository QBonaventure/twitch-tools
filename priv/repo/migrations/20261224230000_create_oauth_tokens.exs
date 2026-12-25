defmodule TwitchTools.Repo.Migrations.CreateOauthTokens do
  use Ecto.Migration

  def change do
    create table(:oauth_tokens, primary_key: false) do
      add :user_id, :string, primary_key: true
      # both tokens are encrypted by TwitchService.OAuth.StoredToken
      add :access_token, :binary, null: false
      add :refresh_token, :binary
      add :scopes, {:array, :string}, null: false, default: []
      add :token_type, :string
      # unix time in seconds
      add :expires_at, :bigint

      timestamps(type: :utc_datetime_usec)
    end
  end
end
