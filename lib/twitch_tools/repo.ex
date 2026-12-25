defmodule TwitchTools.Repo do
  use Ecto.Repo,
    otp_app: :twitch_tools,
    adapter: Ecto.Adapters.Postgres
end
