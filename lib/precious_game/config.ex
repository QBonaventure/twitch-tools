defmodule TwitchService.Precious.Config do
  @moduledoc """
  Settings of the game. Override any of them with

      config :twitch_tools, TwitchService.Precious, cooldown_seconds: 300
  """

  @defaults [
    # Title of the reward the app creates on Twitch (max 45 characters).
    reward_title: "Le Précieuxxx",
    base_cost: 1,
    cost_step: 1,
    cooldown_seconds: 1,
    # false: the reward can also be redeemed while the stream is offline
    live_only: true,
    # {owner} and {cost} are replaced. The description is cut at 200 characters.
    description_template: "[PLACEHOLDER] {owner} détient le précieux.",
    chat_template: "[PLACEHOLDER] {owner} s'empare du précieux ! Prochain coût : {cost}.",
  ]

  def get(key) do
    :twitch_tools
    |> Application.get_env(TwitchService.Precious, [])
    |> Keyword.get(key, Keyword.fetch!(@defaults, key))
  end
end
