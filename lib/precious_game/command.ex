defmodule TwitchService.Precious.Command do
  @moduledoc "The `!precieux` chat command: top 3 of the month and the caller's score."

  alias TwitchService.Precious.Scores
  alias TwitchService.Helix.Chat

  @no_score_message "Personne n'a encore marqué de points ce mois-ci."

  def run(%{user_id: user_id, user_name: user_name}) do
    user_id |> reply(user_name) |> Chat.send_message()
  end

  def reply(user_id, user_name) do
    case Scores.leaderboard() do
      [] -> @no_score_message
      board ->
        top =
          board
          |> Enum.take(3)
          |> Enum.map_join(" | ", &"#{&1.rank}. #{&1.name} (#{Scores.format(&1.points)})")

        mine =
          case Enum.find(board, &(&1.user_id == user_id)) do
            nil -> "#{user_name} : 0 point"
            row -> "#{user_name} : #{Scores.format(row.points)} pts, rang #{row.rank}"
          end

        "Course au précieux : #{top}. #{mine}"
    end
  end
end
