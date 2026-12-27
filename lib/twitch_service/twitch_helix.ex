defmodule TwitchService.Helix do
  require Logger
  alias TwitchService.{OAuth, TokenStore}

  @base_url "https://api.twitch.tv/helix"

  @type http_method :: :get | :post | :put | :delete
  @type token_type :: :app | :broadcaster | :bot
  @type endpoint_url :: String.t()
  @type params :: map()

  @doc """
  Make an HTTP request to the Twitch API.

  `token_type` picks whose token is used: `:app`, `:broadcaster` or `:bot`.
  `params` is the query string for GET and DELETE, the JSON body for POST and PUT.
  A user token is refreshed, and the request retried once, after a 401.
  """
  @spec make_request(http_method(), token_type(), endpoint_url(), params(), boolean()) ::
          {:ok, map()} | {:error, term()}
  def make_request(http_method, token_type, endpoint_url, params, retry? \\ true) do
    with {:ok, access_token} <- fetch_token(token_type) do
      headers = [
        {"Client-ID", OAuth.client_id()},
        {"Authorization", "Bearer #{access_token}"},
        {"Content-Type", "application/json"}
      ]

      case do_request(http_method, @base_url <> endpoint_url, headers, params) do
        {:ok, %HTTPoison.Response{status_code: status, body: body}} when status in 200..299 ->
          {:ok, decode(body)}

        {:ok, %HTTPoison.Response{status_code: 401}} when retry? and token_type != :app ->
          with {:ok, _} <- TokenStore.refresh(user_id(token_type)) do
            make_request(http_method, token_type, endpoint_url, params, false)
          end

        {:ok, %HTTPoison.Response{status_code: status, body: body}} ->
          Logger.error("Twitch API error: #{status} - #{body}")
          {:error, {:api_error, status}}

        {:error, %HTTPoison.Error{reason: reason}} ->
          Logger.error("Twitch API error: #{inspect(reason)}")
          {:error, {:http_error, reason}}
      end
    end
  end

  defp fetch_token(:app), do: TokenStore.fetch_access_token(:app_access_token)
  defp fetch_token(type), do: TokenStore.fetch_access_token(user_id(type))

  defp user_id(:broadcaster), do: OAuth.config()[:broadcaster_id]
  defp user_id(:bot), do: OAuth.config()[:bot_id]

  # 204 No Content has an empty body
  defp decode(""), do: %{}
  defp decode(body), do: Jason.decode!(body)

  defp do_request(:get, url, headers, params) do
    HTTPoison.get(url, headers, params: params)
  end

  defp do_request(:post, url, headers, params) do
    HTTPoison.post(url, Jason.encode!(params), headers)
  end

  defp do_request(:put, url, headers, params) do
    HTTPoison.put(url, Jason.encode!(params), headers)
  end

  defp do_request(:delete, url, headers, params) do
    HTTPoison.delete(url, headers, params: params)
  end
end
