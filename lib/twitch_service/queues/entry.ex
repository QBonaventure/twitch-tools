defmodule TwitchService.Queues.Entry do
  @moduledoc """
  One thing in a queue. Status goes from `waiting` to `running`, then `done`,
  `failed` or `skipped`. A waiting one can also become `expired` or `skipped`.
  """
  use Ecto.Schema

  schema "queue_items" do
    field :queue_id, :integer
    field :type, :string
    field :payload, :map, default: %{}
    field :group_key, :string
    field :count, :integer, default: 1
    field :status, :string, default: "waiting"
    field :error, :string
    field :queued_at, :utc_datetime_usec
    field :started_at, :utc_datetime_usec
    field :finished_at, :utc_datetime_usec
  end
end
