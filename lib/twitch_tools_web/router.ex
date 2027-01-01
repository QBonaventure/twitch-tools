defmodule TwitchToolsWeb.Router do
  use TwitchToolsWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {TwitchToolsWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :owner do
    plug TwitchToolsWeb.Plugs.RequireOwner
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/" do
    forward "/overlay/chat", TwitchService.Chat.OverlayPlug
    forward "/overlay/precious", TwitchService.Precious.OverlayPlug
  end

  scope "/", TwitchToolsWeb do
    pipe_through :browser

    get "/", PageController, :home
  end

  scope "/dashboard", TwitchToolsWeb do
    pipe_through [:browser, :owner]

    get "/", GameController, :index

    live_session :owner, on_mount: TwitchToolsWeb.OwnerAuth do
      live "/live", DashboardLive
      live "/audio", AudioLive
      live "/queues", QueuesLive
      live "/connections", ConnectionsLive
    end

    get "/subscribers", AdminController, :dashboard
    get "/games/:key", GameController, :show
    post "/games/:key", GameController, :update
    post "/games/:key/toggle", GameController, :toggle
    post "/games/:key/actions/:action", GameController, :run_action
  end

  scope "/oauth2/", TwitchToolsWeb do
    pipe_through :browser

    get "/authorize", AuthController, :authorize
    get "/callback", AuthController, :callback
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:twitch_tools, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through [:browser, :owner]

      live_dashboard "/dashboard", metrics: TwitchToolsWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
