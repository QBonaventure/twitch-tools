defmodule TwitchService.Plugins.Secret do
  @moduledoc "Encrypts saved passwords with a key derived from `secret_key_base`."
  @salt "plugin secret"

  def encrypt(value) do
    "enc:" <> Plug.Crypto.encrypt(key(), @salt, value, max_age: :infinity)
  end

  @doc "nil if it cannot be read (the `secret_key_base` changed)."
  def decrypt("enc:" <> data) do
    case Plug.Crypto.decrypt(key(), @salt, data, max_age: :infinity) do
      {:ok, value} -> value
      _ -> nil
    end
  end

  def decrypt(other), do: other

  defp key do
    :twitch_tools
    |> Application.fetch_env!(TwitchToolsWeb.Endpoint)
    |> Keyword.fetch!(:secret_key_base)
  end
end
