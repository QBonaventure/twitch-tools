defmodule TwitchService.Precious.Scores do
  @moduledoc """
  Monthly scores. A month runs on Europe/Paris time; Postgres does the
  conversion, so no time zone library is needed.

      TwitchService.Precious.Scores.leaderboard()                  # this month
      TwitchService.Precious.Scores.leaderboard(~D[2026-12-01])    # any month
  """
  import Ecto.Query

  alias TwitchTools.Repo
  alias TwitchService.Precious.Score

  @doc "First day of the Europe/Paris month containing the given instant."
  def month_of(%DateTime{} = at \\ DateTime.utc_now()) do
    %{rows: [[date]]} =
      Repo.query!(
        "SELECT date_trunc('month', $1::timestamptz AT TIME ZONE 'Europe/Paris')::date",
        [at]
      )

    date
  end

  @doc "Everyone's score for a month, best first. Ties share the same rank."
  def leaderboard(month \\ month_of(), limit \\ nil) do
    month = Date.beginning_of_month(month)

    query =
      from s in Score,
        where: s.month == ^month,
        order_by: [desc: s.points, asc: s.user_login],
        select: %{user_id: s.user_id, login: s.user_login, name: s.user_name, points: s.points}

    query
    |> Repo.all()
    |> Enum.map_reduce({0, nil, 0}, fn row, {position, previous, rank} ->
      position = position + 1

      rank =
        if previous && Decimal.equal?(row.points, previous), do: rank, else: position

      {Map.put(row, :rank, rank), {position, row.points, rank}}
    end)
    |> elem(0)
    |> then(fn rows -> if limit, do: Enum.take(rows, limit), else: rows end)
  end

  @doc "The user's row (with `:rank`) for a month, or nil."
  def find(user_id, month \\ month_of()) do
    Enum.find(leaderboard(month), &(&1.user_id == user_id))
  end

  @doc """
  Points earned for one minute: 1, reduced for the top 3 (`rank` is the rank
  before this minute), and halved again when the owner redeemed it twice or
  more in a row.
  """
  def points_for(rank, streak) do
    rank_factor =
      case rank do
        1 -> "0.4"
        2 -> "0.7"
        3 -> "0.9"
        _ -> "1"
      end

    streak_factor = if streak >= 2, do: "0.5", else: "1"

    Decimal.mult(Decimal.new(rank_factor), Decimal.new(streak_factor))
  end

  @doc "Adds one minute of points to the owner."
  def award_minute(%{owner_id: user_id} = owner, month \\ month_of()) do
    rank =
      case find(user_id, month) do
        nil -> nil
        row -> row.rank
      end

    points = points_for(rank, owner.streak)

    Repo.insert!(
      %Score{
        month: month,
        user_id: user_id,
        user_login: owner.owner_login,
        user_name: owner.owner_name,
        points: points
      },
      on_conflict:
        from(s in Score,
          update: [
            inc: [points: ^points],
            set: [
              user_login: ^owner.owner_login,
              user_name: ^owner.owner_name,
              updated_at: ^DateTime.utc_now()
            ]
          ]
        ),
      conflict_target: [:month, :user_id]
    )

    points
  end

  @spec adjust(
          %{:id => any(), :login => any(), :name => any(), optional(any()) => any()},
          binary() | integer() | Decimal.t()
        ) :: any()
  @doc "Adds (or removes, never below zero) points to a viewer for this month."
  def adjust(%{id: user_id, login: login, name: name}, amount) do
    amount = Decimal.new(amount)

    Repo.insert!(
      %Score{
        month: month_of(),
        user_id: user_id,
        user_login: login,
        user_name: name,
        points: Decimal.max(amount, Decimal.new(0))
      },
      on_conflict:
        from(s in Score,
          update: [
            set: [
              points: fragment("GREATEST(? + ?, 0)", s.points, ^amount),
              updated_at: ^DateTime.utc_now()
            ]
          ]
        ),
      conflict_target: [:month, :user_id]
    )
  end

  @doc "Points as text, without useless zeros: 12, 3.4, 0.35"
  def format(%Decimal{} = points) do
    points |> Decimal.normalize() |> Decimal.to_string(:normal)
  end
end
