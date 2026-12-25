defmodule TwitchService.Helix do
  require Logger
  alias TwitchService.OAuth

  @base_url "https://api.twitch.tv/helix"

  @type http_method :: :get | :post | :put | :delete
  @type token_type :: :user | :app
  @type endpoint_url :: String.t()
  @type params :: map()

  @doc """
  Make an HTTP request to the Twitch API.

  ## Parameters
  - `http_method`: The HTTP method to use (:get, :post, :put, :delete).
  - `token_type`: The type of token to use (:user, :app).
  - `endpoint_url`: The URL of the endpoint.
  - `params`: The parameters for the request.

  ## Returns
  - `{:ok, response}`: A tuple with the HTTP response.
  - `{:error, reason}`: A tuple with the error reason.
  """
  @spec make_request(http_method(), token_type(), endpoint_url(), params()) :: {:ok, map()} | {:error, term()}
  def make_request(http_method, token_type, endpoint_url, params) do
    token = get_token(token_type)

    case token do
      {:ok, %{"access_token" => access_token}} ->
        headers = [{"Client-ID", OAuth.client_id()}, {"Authorization", "Bearer #{access_token}"}]
        url = @base_url <> endpoint_url

        case do_request(http_method, url, headers, params) do
          {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
            {:ok, Jason.decode!(body)}

          {:ok, %HTTPoison.Response{status_code: status, body: body}} ->
            Logger.error("Twitch API error: #{status} - #{body}")
            {:error, {:api_error, status}}

          {:error, %HTTPoison.Error{reason: reason}} ->
            Logger.error("Twitch API error: #{inspect(reason)}")
            {:error, {:http_error, reason}}
        end

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp get_token(:user) do
    case OAuth.get_user_token() do
      {:ok, token} -> {:ok, token}
      {:error, reason} -> {:error, {:token_error, reason}}
    end
  end

  defp get_token(:app) do
    case OAuth.get_app_token() do
      {:ok, token} -> {:ok, token}
      {:error, reason} -> {:error, {:token_error, reason}}
    end
  end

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
