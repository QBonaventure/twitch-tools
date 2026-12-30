defmodule TwitchService.Audio.Output do
  @moduledoc "Saved settings of one system audio device."
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:device_id, :string, autogenerate: false}

  schema "audio_outputs" do
    field :name, :string
    field :label, :string
    field :enabled, :boolean, default: false

    timestamps(type: :utc_datetime)
  end

  def changeset(output, attrs) do
    output
    # empty_values: a blank label is stored as nil
    |> cast(attrs, [:name, :label, :enabled], empty_values: [""])
    |> update_change(:label, &trim/1)
    |> validate_required([:device_id, :name])
    |> validate_length(:label, max: 60)
    |> unique_constraint(:label, message: "is already used by another device")
  end

  defp trim(nil), do: nil

  defp trim(label) do
    case String.trim(label) do
      "" -> nil
      trimmed -> trimmed
    end
  end
end
