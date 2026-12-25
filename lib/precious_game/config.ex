defmodule TwitchService.Precious.Config do
  @moduledoc """
  Settings of the game. Override any of them with

      config :twitch_tools, TwitchService.Precious, cooldown_seconds: 300
  """

  @defaults [
    # Title of the reward the app creates on Twitch (max 45 characters).
    reward_title: "Le Précieuxxx",
    # Only set this to force a reward id. It must have been created by this app.
    reward_id: nil,
    base_cost: 1,
    cost_step: 1,
    cooldown_seconds: 1,
    # {owner} and {cost} are replaced. The description is cut at 200 characters.
    description_template: "[PLACEHOLDER] {owner} détient le précieux.",
    chat_template: "[PLACEHOLDER] {owner} s'empare du précieux ! Prochain coût : {cost}.",
    tick_ms: 1_000,
    autostart: true,
    # Extra options given to Req (used by tests).
    req_options: []
  ]

  def get(key) do
    :twitch_tools
    |> Application.get_env(TwitchService.Precious, [])
    |> Keyword.get(key, Keyword.fetch!(@defaults, key))
  end

  def render(template_key, assigns) do
    Enum.reduce(assigns, get(template_key), fn {name, value}, text ->
      String.replace(text, "{#{name}}", to_string(value))
    end)
  end
end
