defmodule TwitchTools.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      TwitchToolsWeb.Telemetry,
      TwitchTools.Repo,
      {DNSCluster, query: Application.get_env(:twitch_tools, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: TwitchTools.PubSub},
      # Start a worker by calling: TwitchTools.Worker.start_link(arg)
      # {TwitchTools.Worker, arg},
      # Start to serve requests, typically the last entry
      TwitchService.Chat.Live,
      TwitchService.Chat.CssWatcher,
      {Task.Supervisor, name: TwitchService.TaskSupervisor},
      TwitchToolsWeb.Endpoint,
      TwitchService.TokenStore,
      TwitchService.Chat.Broker,
      TwitchService.Games.Supervisor,
      TwitchService.Plugins.Supervisor,
      TwitchService.Queues.Supervisor,
      TwitchService.EventSub.Manager,
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: TwitchTools.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    TwitchToolsWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
