defmodule TwitchService.Plugins.Record do
  @moduledoc "A saved connection: which plugin, and its settings."
  use Ecto.Schema
  import Ecto.Changeset

  schema "connections" do
    field :plugin, :string
    field :name, :string
    field :config, :map, default: %{}, redact: true
    field :enabled, :boolean, default: true

    timestamps(type: :utc_datetime)
  end

  def changeset(record, attrs) do
    record
    |> cast(attrs, [:plugin, :name, :config, :enabled])
    |> update_change(:name, &String.trim/1)
    |> validate_required([:plugin, :name])
    |> validate_length(:name, max: 60)
    |> unique_constraint(:name)
  end
end
