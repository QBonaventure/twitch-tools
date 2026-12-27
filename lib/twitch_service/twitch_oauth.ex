defmodule TwitchService.OAuth do
  @moduledoc """
  Module to handle OAuth2 authorization with Twitch.
  """
  require Logger

  @scopes ["channel:read:subscriptions" | TwitchService.OAuth.Scopes.required()]

  def client_id(), do: config()[:client_id]

  def authorize_bot_url do
    query =
      URI.encode_query(
        client_id: config()[:client_id],
        redirect_uri: config()[:redirect_uri],
        response_type: "code",
        scope: "user:write:chat user:manage:whispers"
      )

    "#{config()[:authorize_url]}?#{query}"
  end

  def get_app_token do
    headers = [{"Content-Type", "application/x-www-form-urlencoded"}]
    body = URI.encode_query([
      client_id: config()[:client_id],
      client_secret: config()[:client_secret],
      grant_type: "client_credentials"
    ])

    case HTTPoison.post(config()[:token_url], body, headers) do
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
        {:ok, Jason.decode!(body)}

      {:ok, %HTTPoison.Response{status_code: _status_code, body: _body}} ->
        {:error, "Failed to get app access token"}

      {:error, %HTTPoison.Error{reason: _reason}} ->
        {:error, "HTTP error"}
    end
  end



  @doc """
  Generates the authorization URL for the user to log in and grant permissions.
  """
  def authorize_url do
    query_params = [
      client_id: config()[:client_id],
      redirect_uri: config()[:redirect_uri],
      response_type: "code",
      scope: Enum.join(@scopes, " ")
    ]

    "#{config()[:authorize_url]}?#{URI.encode_query(query_params)}"
  end

  @doc """
  Exchanges the authorization code for an access token.
  """
  def exchange_code(code) do
    headers = [{"Content-Type", "application/x-www-form-urlencoded"}]
    body = URI.encode_query([
      client_id: config()[:client_id],
      client_secret: config()[:client_secret],
      code: code,
      redirect_uri: config()[:redirect_uri],
      grant_type: "authorization_code"
    ])

    case HTTPoison.post(config()[:token_url], body, headers) do
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
        {:ok, Jason.decode!(body)}

      {:ok, %HTTPoison.Response{status_code: _status_code, body: _body}} ->
        {:error, "Failed to exchange code"}

      {:error, %HTTPoison.Error{reason: _reason}} ->
        {:error, "HTTP error"}
    end
  end

  @spec request(binary(), any(), :delete | :get | :head | :options | :patch | :post | :put) ::
          {:error, <<_::80, _::_*96>>} | {:ok, any()}
  @doc """
  Makes a request to the Twitch API using the access token.
  """
  def request(url, access_token, method \\ :get, headers \\ [], body \\ "") do
    headers = [
      {"Authorization", "Bearer #{access_token}"},
      {"Client-Id", config()[:client_id]}
      | headers]

    case HTTPoison.request(method, url, body, headers) do
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
        {:ok, Jason.decode!(body)}

      {:ok, %HTTPoison.Response{status_code: status_code, body: body}} ->
        Logger.error("Failed to make request: #{status_code} - #{body}")
        {:error, "Failed to make request"}

      {:error, %HTTPoison.Error{reason: reason}} ->
        Logger.error("HTTP error: #{reason}")
        {:error, "HTTP error"}
    end
  end

  @spec config() :: keyword()
  def config do
    Application.fetch_env!(:twitch_tools, TwitchService)
  end

end
