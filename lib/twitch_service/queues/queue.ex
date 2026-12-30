defmodule TwitchService.Queues.Queue do
  @moduledoc "A queue and its settings. A higher priority goes first."
  use Ecto.Schema
  import Ecto.Changeset

  schema "queues" do
    field :name, :string
    field :priority, :integer, default: 0
    field :paused, :boolean, default: false
    field :max_at_once, :integer, default: 1
    field :max_wait, :integer
    field :time_limit, :integer, default: 900
    field :group_items, :boolean, default: true

    timestamps(type: :utc_datetime)
  end

  def changeset(queue, attrs) do
    queue
    |> cast(attrs, [:name, :priority, :paused, :max_at_once, :max_wait, :time_limit, :group_items],
      empty_values: [""]
    )
    |> validate_required([:name, :priority, :max_at_once])
    |> validate_length(:name, max: 60)
    |> validate_number(:max_at_once, greater_than: 0, less_than_or_equal_to: 20)
    |> validate_number(:max_wait, greater_than: 0)
    |> validate_number(:time_limit, greater_than: 0, less_than_or_equal_to: 86_400)
    |> unique_constraint(:name)
  end
end
