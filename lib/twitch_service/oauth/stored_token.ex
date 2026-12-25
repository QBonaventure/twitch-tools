defmodule TwitchService.OAuth.StoredToken do
  @moduledoc """
  A user token as saved in the database. The access and refresh tokens are
  encrypted with a key derived from the endpoint's `secret_key_base`, so a
  leaked database dump does not give access to the channel.
  """
  use Ecto.Schema
  import Ecto.Query, only: [where: 2]
  require Logger

  alias TwitchTools.Repo

  @salt "twitch oauth token"

  @primary_key {:user_id, :string, autogenerate: false}
  schema "oauth_tokens" do
    field :access_token, :binary, redact: true
    field :refresh_token, :binary, redact: true
    field :scopes, {:array, :string}, default: []
    field :token_type, :string
    field :expires_at, :integer

    timestamps(type: :utc_datetime_usec)
  end

  @doc "Inserts or replaces the user's token."
  def save(user_id, token) do
    row = %__MODULE__{
      user_id: user_id,
      access_token: encrypt(token.access_token),
      refresh_token: encrypt(token.refresh_token),
      scopes: token.scopes,
      token_type: token.token_type,
      expires_at: token.expires_at
    }

    Repo.insert(row,
      on_conflict: {:replace_all_except, [:user_id, :inserted_at]},
      conflict_target: :user_id
    )
  end

  @doc "Every saved token as `{user_id, token}`. Unreadable rows are skipped."
  def load_all do
    Enum.flat_map(Repo.all(__MODULE__), fn row ->
      with {:ok, access} <- decrypt(row.access_token),
           {:ok, refresh} <- decrypt(row.refresh_token) do
        token = %{
          access_token: access,
          refresh_token: refresh,
          scopes: row.scopes,
          token_type: row.token_type,
          expires_at: row.expires_at
        }

        [{row.user_id, token}]
      else
        _ ->
          Logger.error(
            "Cannot decrypt the token of user #{row.user_id} " <>
              "(did secret_key_base change?). Authorize again."
          )

          []
      end
    end)
  end

  def delete(user_id) do
    Repo.delete_all(where(__MODULE__, user_id: ^user_id))
  end

  # max_age: :infinity, otherwise Plug.Crypto rejects data older than a day.
  defp encrypt(nil), do: nil

  defp encrypt(value),
    do: Plug.Crypto.encrypt(secret(), @salt, value, max_age: :infinity)

  defp decrypt(nil), do: {:ok, nil}

  defp decrypt(value),
    do: Plug.Crypto.decrypt(secret(), @salt, value, max_age: :infinity)

  defp secret do
    :twitch_tools
    |> Application.fetch_env!(TwitchToolsWeb.Endpoint)
    |> Keyword.fetch!(:secret_key_base)
  end
end
