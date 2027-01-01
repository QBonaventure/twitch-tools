defmodule TwitchService.Dashboard.SavedLayout do
  @moduledoc false
  use Ecto.Schema

  schema "dashboard_layouts" do
    field :name, :string
    field :tree, :map

    timestamps(type: :utc_datetime)
  end
end
