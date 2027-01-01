defmodule TwitchService.Dashboard do
  @moduledoc """
  The live dashboard: its saved layout and the boxes that can be put in it.

  A box is a LiveView using `TwitchToolsWeb.Box`. The app's own are listed
  here, a plugin lists its own in `c:TwitchService.Plugins.Plugin.boxes/0`.
  """
  alias TwitchService.Dashboard.{Layout, SavedLayout}
  alias TwitchService.Plugins
  alias TwitchTools.Repo

  @core [
    TwitchToolsWeb.Boxes.Chat,
    TwitchToolsWeb.Boxes.Events,
    TwitchToolsWeb.Boxes.Queues,
    TwitchToolsWeb.Boxes.Stream
  ]

  @doc "Every available box as `%{id, name, plugin, module}`."
  def boxes do
    core = Enum.map(@core, &describe(&1, nil))

    plugin =
      for plugin <- Plugins.installed(),
          function_exported?(Code.ensure_loaded!(plugin), :boxes, 0),
          module <- plugin.boxes() do
        describe(module, plugin.id())
      end

    core ++ plugin
  end

  defp describe(module, plugin),
    do: module.box() |> Map.merge(%{module: module, plugin: plugin})

  def fetch_box(id), do: Enum.find(boxes(), &(&1.id == id))

  # one layout for now; the table is ready for several
  def load(name \\ "default") do
    case Repo.get_by(SavedLayout, name: name) do
      nil -> Layout.default()
      saved -> saved.tree
    end
  end

  def save(tree, name \\ "default") do
    Repo.insert!(%SavedLayout{name: name, tree: tree},
      on_conflict: {:replace, [:tree, :updated_at]},
      conflict_target: :name
    )

    :ok
  end
end
