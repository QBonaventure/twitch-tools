defmodule TwitchService.Dashboard.BoxSettings do
  @moduledoc "Whatever a box wants to remember, one map per key."
  use Ecto.Schema

  alias TwitchTools.Repo

  @primary_key {:key, :string, autogenerate: false}
  schema "box_settings" do
    field :data, :map
  end

  def get(key) do
    case Repo.get(__MODULE__, key) do
      nil -> %{}
      row -> row.data
    end
  end

  def put(key, data) do
    Repo.insert!(%__MODULE__{key: key, data: data},
      on_conflict: {:replace, [:data]},
      conflict_target: :key
    )

    :ok
  end
end
