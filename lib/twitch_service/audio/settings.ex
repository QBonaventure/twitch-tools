defmodule TwitchService.Audio.Settings do
  @moduledoc "Global audio settings, a single row with id 1."
  use Ecto.Schema

  @primary_key {:id, :integer, autogenerate: false}

  schema "audio_settings" do
    field :base_volume, :integer, default: 100

    timestamps(type: :utc_datetime)
  end
end
