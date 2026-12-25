defmodule TwitchService.TokenStore do
  @moduledoc """
  Twitch tokens. User tokens are saved in the database (see
  `TwitchService.OAuth.StoredToken`) and cached in ETS for fast reads.
  The app token stays in memory: it can be requested again at any time.

  Must be started after `TwitchTools.Repo`.
  """
  use GenServer

  require Logger

  alias TwitchService.OAuth.StoredToken

  @table __MODULE__
  @expiry_margin 60

  @type user_id :: String.t()
  @type token :: %{
          access_token: String.t(),
          refresh_token: String.t() | nil,
          scopes: [String.t()],
          token_type: String.t() | nil,
          expires_at: integer() | nil
        }

  ##############################################################################
  ##########                      Client API                          ##########
  ##############################################################################

  @spec start_link(keyword()) :: GenServer.on_start()
  def start_link(opts \\ []) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  @spec put(user_id(), String.t()) :: {:ok, token()} | {:error, term()}
  def put(user_id, token_response) when is_binary(user_id) and is_map(token_response) do
    GenServer.call(__MODULE__, {:put, user_id, token_response})
  end

  @spec get(:app_access_token) :: {:ok, token()} | {:error, term()}
  def get(:app_access_token) do
    GenServer.call(__MODULE__, {:get_app_token})
  end

  @spec get(user_id()) :: {:ok, token()} | :error
  def get(user_id) do
    case :ets.lookup(@table, user_id) do
      [{^user_id, token}] -> {:ok, token}
      [] -> :error
    end
  end

  @spec fetch_access_token(:app_access_token) :: {:ok, String.t()} | {:error, term()}
  def fetch_access_token(:app_access_token) do
    GenServer.call(__MODULE__, :fetch_app_token, 15_000)
  end

  @spec fetch_access_token(user_id()) :: {:ok, String.t()} | {:error, term()}
  def fetch_access_token(user_id) do
    case get(user_id) do
      {:ok, token} ->
        if expired?(token) do
          GenServer.call(__MODULE__, {:ensure_fresh, user_id}, 15_000)
        else
          {:ok, token.access_token}
        end

      :error ->
        {:error, :not_found}
    end
  end

  @spec refresh(user_id()) :: {:ok, String.t()} | {:error, term()}
  def refresh(user_id) do
    GenServer.call(__MODULE__, {:refresh, user_id}, 15_000)
  end

  @spec delete(user_id()) :: :ok
  def delete(user_id) do
    GenServer.call(__MODULE__, {:delete, user_id})
  end

  ##############################################################################
  ##########                  GenServer Callbacks                     ##########
  ##############################################################################

  @impl true
  def init(_opts) do
    :ets.new(@table, [:named_table, :protected, :set, read_concurrency: true])
    :ets.insert(@table, StoredToken.load_all())
    {:ok, %{app_access_token: build_app_token()}}
  end

  @impl true
  def handle_call({:put, user_id, response}, _from, state) do
    reply =
      case build_token(response, nil) do
        {:ok, token} ->
          with :ok <- persist(user_id, token), do: {:ok, token}

        {:error, _reason} = error ->
          error
      end

    {:reply, reply, state}
  end

  def handle_call({:refresh, user_id}, _from, state) do
    {:reply, do_refresh(user_id), state}
  end

  def handle_call({:ensure_fresh, user_id}, _from, state) do
    reply =
      case get(user_id) do
        {:ok, token} ->
          if expired?(token), do: do_refresh(user_id), else: {:ok, token.access_token}

        :error ->
          {:error, :not_found}
      end

    {:reply, reply, state}
  end

  def handle_call({:delete, user_id}, _from, state) do
    forget(user_id)
    {:reply, :ok, state}
  end

  def handle_call({:get_app_token}, _from, state) do
    {:reply, state[:app_access_token], state}
  end

  def handle_call(:fetch_app_token, _from, state) do
    current =
      case state.app_access_token do
        {:ok, token} -> if expired?(token), do: build_app_token(), else: {:ok, token}
        {:error, _} -> build_app_token()
      end

    reply =
      case current do
        {:ok, token} -> {:ok, token.access_token}
        error -> error
      end

    {:reply, reply, %{state | app_access_token: current}}
  end

  ##############################################################################
  ##########                   Private Functions                      ##########
  ##############################################################################

  defp do_refresh(user_id) do
    with {:ok, token} <- get_or_not_found(user_id),
         {:ok, response} <- request_refresh(token),
         {:ok, new_token} <- build_token(response, token) do
      # Twitch may have replaced the refresh token: keep the new one usable
      # even if the database is down (persist/2 logs the failure).
      persist(user_id, new_token)
      :ets.insert(@table, {user_id, new_token})
      {:ok, new_token.access_token}
    else
      {:error, {:refresh_rejected, _status}} = error ->
        forget(user_id)
        error

      {:error, _reason} = error ->
        error
    end
  end

  # Saves to the database, then updates the cache. A database problem is
  # reported instead of crashing the server, which would empty the cache.
  defp persist(user_id, token) do
    case StoredToken.save(user_id, token) do
      {:ok, _} ->
        :ets.insert(@table, {user_id, token})
        :ok

      {:error, reason} ->
        persist_failed(reason)
    end
  rescue
    error -> persist_failed(error.__struct__)
  end

  # Only the error type is logged: the details could contain the token.
  defp persist_failed(reason) do
    kind = if is_atom(reason), do: inspect(reason), else: "invalid data"
    Logger.error("Could not save the Twitch token: #{kind}")
    {:error, :not_persisted}
  end

  defp forget(user_id) do
    :ets.delete(@table, user_id)
    StoredToken.delete(user_id)
  end

  defp get_or_not_found(user_id) do
    case get(user_id) do
      {:ok, token} -> {:ok, token}
      :error -> {:error, :not_found}
    end
  end

  defp request_refresh(%{refresh_token: nil}), do: {:error, :no_refresh_token}

  defp request_refresh(%{refresh_token: refresh_token}) do
    config = TwitchService.OAuth.config()
    headers = [{"Content-Type", "application/x-www-form-urlencoded"}]

    body =
      URI.encode_query(
        grant_type: "refresh_token",
        refresh_token: refresh_token,
        client_id: config[:client_id],
        client_secret: config[:client_secret]
      )

    case HTTPoison.post(config[:token_url], body, headers) do
      {:ok, %HTTPoison.Response{status_code: 200, body: response_body}} ->
        {:ok, Jason.decode!(response_body)}

      {:ok, %HTTPoison.Response{status_code: status, body: response_body}} when status in [400, 401] ->
        Logger.error("Twitch token refresh rejected: #{status} - #{response_body}")
        {:error, {:refresh_rejected, status}}

      {:ok, %HTTPoison.Response{status_code: status, body: response_body}} ->
        Logger.error("Twitch token refresh failed: #{status} - #{response_body}")
        {:error, {:refresh_failed, status}}

      {:error, %HTTPoison.Error{reason: reason}} ->
        Logger.error("Twitch token refresh HTTP error: #{inspect(reason)}")
        {:error, {:http_error, reason}}
    end
  end

  def build_app_token() do
    with {:ok, response} <- TwitchService.OAuth.get_app_token(),
         {:ok, token} <- build_token(response, nil) do
      {:ok, token}
    else
      {:error, reason} ->
        Logger.error("Failed to build app access token: #{inspect(reason)}")
        {:error, reason}
    end
  end

  defp build_token(%{"access_token" => access_token} = response, previous) do
    previous_refresh_token = previous && previous.refresh_token

    {:ok,
     %{
       access_token: access_token,
       refresh_token: Map.get(response, "refresh_token", previous_refresh_token),
       scopes: List.wrap(Map.get(response, "scope", [])),
       token_type: Map.get(response, "token_type"),
       expires_at: expires_at(response)
     }}
  end

  defp build_token(_response, _previous), do: {:error, :invalid_token_response}

  defp expires_at(%{"expires_in" => expires_in}) when is_integer(expires_in) do
    System.system_time(:second) + expires_in
  end

  defp expires_at(_response), do: nil

  defp expired?(%{expires_at: expires_at}) do
    expires_at && expires_at - @expiry_margin <= System.system_time(:second)
  end
end
