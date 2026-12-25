defmodule TwitchService.Chat.Rules do
  @moduledoc """
  The match-making rules. Rules run top to bottom; each one has:

    * `:name`   - for logs
    * `:match`  - fn msg -> boolean
    * `:handle` - fn msg -> any (runs in its own task)
    * `:halt`   - optional, true = stop evaluating further rules after a match

  `msg` is the map built by `MyApp.Chat.Broker.normalize/1`.
  """
  require Logger

  def all do
    [
      %{
        name: :record,
        match: fn _msg -> true end,
        handle: &TwitchService.Chat.Store.record/1
      },
      # Ignore your own messages (and bots) so you never react to yourself.
      # %{
      #   name: :ignore_self,
      #   halt: true,
      #   match: &from_self?/1,
      #   handle: fn _msg -> :ok end
      # },
      # Commands declared by the games (ignored while a game is disabled).
      %{
        name: :game_command,
        match: &TwitchService.Games.command?/1,
        handle: &TwitchService.Games.command/1
      },
      %{
        name: :hello_command,
        match: &command?(&1, "hello"),
        handle: fn msg -> Logger.info("#{msg.user_name} said hello") end
      },
      %{
        name: :first_args,
        match: &command?(&1, "shoutout"),
        handle: fn %{command: {_cmd, args}} = msg ->
          Logger.info("#{msg.user_name} wants a shoutout for #{inspect(args)}")
        end
      },
      %{
        name: :mod_keyword_alert,
        match: &(moderator?(&1) and contains_any?(&1, ~w(raid clip))),
        handle: fn msg -> Logger.info("Mod keyword from #{msg.user_name}: #{msg.text}") end
      },
      %{
        name: :url_in_chat,
        match: &(not moderator?(&1) and Regex.match?(~r{https?://}i, &1.text)),
        handle: fn msg -> Logger.warning("Link from #{msg.user_name}: #{msg.text}") end
      }
    ]
  end

  ## Matchers

  def command?(%{command: {cmd, _args}}, name), do: cmd == name
  def command?(_msg, _name), do: false

  def moderator?(msg), do: Enum.any?(msg.roles, &(&1 in ["moderator", "broadcaster"]))

  def subscriber?(msg), do: "subscriber" in msg.roles

  def contains_any?(msg, words) do
    down = String.downcase(msg.text)
    Enum.any?(words, &String.contains?(down, &1))
  end

  defp from_self?(msg) do
    msg.user_id == Application.fetch_env!(:twitch_tools, TwitchService)[:broadcaster_id]
  end
end
