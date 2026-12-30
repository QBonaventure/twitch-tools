defmodule TwitchService.Plugins.Supervisor do
  @moduledoc "Holds the connections of every plugin."
  use Supervisor

  def start_link(opts \\ []), do: Supervisor.start_link(__MODULE__, opts, name: __MODULE__)

  @impl true
  def init(_opts) do
    children =
      if Application.get_env(:twitch_tools, :start_plugins, true),
        do: children() ++ [boot()],
        else: []

    Supervisor.init(children, strategy: :rest_for_one)
  end

  @doc false
  def children do
    [
      {Registry, keys: :unique, name: TwitchService.Plugins.Registry},
      {DynamicSupervisor, name: TwitchService.Plugins.ConnectionSupervisor}
    ]
  end

  defp boot, do: {Task, &TwitchService.Plugins.start_enabled/0}
end
