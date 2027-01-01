defmodule TwitchService.OAuth.Scopes do
    @required ~w(
    user:read:chat
    user:write:chat
    channel:read:redemptions
    channel:manage:redemptions
    moderator:manage:banned_users
    user:manage:whispers
    moderator:read:followers
    channel:read:subscriptions
    bits:read
  )
  def required, do: @required
  def missing(granted), do: @required -- granted
  def up_to_date?(granted), do: missing(granted) == []

end
