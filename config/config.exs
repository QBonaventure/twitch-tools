# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :twitch_tools,
  ecto_repos: [TwitchTools.Repo],
  generators: [timestamp_type: :utc_datetime]

# Services and devices the app can drive, each in its own folder under lib/plugins
config :twitch_tools, plugins: [TwitchService.Plugins.Obs]

# Configure the endpoint
config :twitch_tools, TwitchToolsWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: TwitchToolsWeb.ErrorHTML, json: TwitchToolsWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: TwitchTools.PubSub,
  live_view: [signing_salt: "HkOz4nXB"]

# Configure LiveView
config :phoenix_live_view,
  # the attribute set on all root tags. Used for Phoenix.LiveView.ColocatedCSS.
  root_tag_attribute: "phx-r"

# Configure the mailer
#
# By default it uses the "Local" adapter which stores the emails
# locally. You can see the emails in your browser, at "/dev/mailbox".
#
# For production it's recommended to configure a different adapter
# at the `config/runtime.exs`.
config :twitch_tools, TwitchTools.Mailer, adapter: Swoosh.Adapters.Local

# Configure esbuild (the version is required)
config :esbuild,
  version: "0.25.4",
  twitch_tools: [
    args:
      ~w(js/app.js --bundle --target=es2022 --outdir=../priv/static/assets/js --external:/fonts/* --external:/images/* --alias:@=.),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure tailwind (the version is required)
config :tailwind,
  version: "4.3.3",
  twitch_tools: [
    args: ~w(
      --input=assets/css/app.css
      --output=priv/static/assets/css/app.css
    ),
    cd: Path.expand("..", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

config :twitch_tools, TwitchService,
  redirect_uri: "http://localhost:4000/oauth2/callback",
  token_url: System.get_env("TWITCH_OAUTH_TOKEN_URL", "https://id.twitch.tv/oauth2/token"),
  authorize_url: System.get_env("TWITCH_OAUTH_AUTHORIZE_URL", "https://id.twitch.tv/oauth2/authorize")

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.

import_config "#{config_env()}.exs"
