defmodule TwitchService.Games.Supervisor do
  @moduledoc "The live status watcher and one process per game."
  use Supervisor

  alias TwitchService.Games

  def start_link(_opts), do: Supervisor.start_link(__MODULE__, nil, name: __MODULE__)

  @impl true
  def init(_) do
    servers = Enum.map(Games.modules(), &{Games.Server, &1})

    children = [{Registry, keys: :unique, name: Games.Registry}, Games.Stream | servers]

    Supervisor.init(children, strategy: :one_for_one)
  end
end
