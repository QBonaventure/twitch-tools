defmodule TwitchService.Helix.Users do
  require Logger
  alias TwitchService.Helix
  alias TwitchService.Helix.Data.User

  @endpoint_url "/users"

  @doc """
  Retrieve users based on the provided parameter.

  ## Parameters
  - `ids` (list of String.t()): The IDs of the users to get.
  - `logins` (list of String.t()): The logins of the users to get.
  - `id` (String.t()): The ID of the user to get.
  - `login` (String.t()): The login of the user to get.

  ## Returns
  - `{:ok, %User{}}`: A tuple with the user data.
  - `{:error, reason}`: A tuple with the error reason.
  """
  @spec get(list(String.t()) | String.t() | integer() | list(integer())) :: {:ok, %User{}} | {:error, term()}
  def get(ids) when is_list(ids) do
    params = %{"id" => Enum.join(ids, ",")}
    Helix.make_request(:get, :app, @endpoint_url, params)
    |> handle_response()
  end

  def get(logins) when is_list(logins) do
    params = %{"login" => Enum.join(logins, ",")}
    Helix.make_request(:get, :app, @endpoint_url, params)
    |> handle_response()
  end

  def get(id) when is_integer(id) do
    params = %{"id" => id}
    Helix.make_request(:get, :app, @endpoint_url, params)
    |> handle_response()
  end

  def get(login) do
    params = %{"login" => login}
    Helix.make_request(:get, :app, @endpoint_url, params)
    |> handle_response()
  end

  defp handle_response({:ok, %{"data" => users}}) do
    IO.inspect users
    {:ok, Enum.map(users, &User.from_map/1)}
  end

  defp handle_response({:error, reason}) do
    {:error, reason}
  end

end
