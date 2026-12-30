defmodule TwitchService.Queues.Supervisor do
  @moduledoc """
  The scheduler and the running items. `:one_for_all`: if the scheduler
  crashes, the items it no longer knows about are stopped too.
  """
  use Supervisor

  def start_link(opts \\ []) do
    Supervisor.start_link(__MODULE__, opts, name: __MODULE__)
  end

  @impl true
  def init(_opts) do
    children =
      if Application.get_env(:twitch_tools, :start_queues, true) do
        children()
      else
        []
      end

    Supervisor.init(children, strategy: :one_for_all)
  end

  @doc false
  def children do
    [
      {DynamicSupervisor, name: TwitchService.Queues.ItemSupervisor},
      TwitchService.Queues.Scheduler
    ]
  end
end
