defmodule TwitchService.Queues.Link do
  @moduledoc """
  A rule between two queues:

    * `"exclusive"` - they never run items at the same time (works both ways)
    * `"holds"` - `other_id` starts nothing while `queue_id` has items running or waiting
  """
  use Ecto.Schema

  schema "queue_rules" do
    field :queue_id, :integer
    field :other_id, :integer
    field :kind, :string
  end
end
