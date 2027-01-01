defmodule TwitchService.Events.Event do
  @moduledoc false
  use Ecto.Schema

  schema "stream_events" do
    field :kind, :string
    field :user_name, :string
    field :detail, :string

    timestamps(updated_at: false, type: :utc_datetime_usec)
  end
end
