defmodule TwitchService.Dashboard.Layout do
  @moduledoc """
  The live dashboard screen as a tree, split like an editor. A node is a pane
  (`"leaf"`) or two nodes side by side (`"row"`) or stacked (`"col"`), `"ratio"`
  being the share of the first one. Maps with string keys: it is saved as JSON.
  """

  @min 0.1

  def leaf(id, box \\ nil), do: %{"id" => id, "box" => box, "connection" => nil}

  def split_node(id, dir, ratio, a, b),
    do: %{"id" => id, "dir" => dir, "ratio" => ratio, "a" => a, "b" => b}

  def default do
    split_node(1, "row", 0.6, leaf(2, "chat"), split_node(3, "col", 0.5, leaf(4, "queues"), leaf(5, "events")))
  end

  @doc "Cuts a pane in two, `\"row\"` adding a new one to the right, `\"col\"` below."
  def split(tree, id, dir) when dir in ["row", "col"] do
    next = max_id(tree) + 1
    update(tree, id, &split_node(next, dir, 0.5, &1, leaf(next + 1)))
  end

  @doc "Removes a pane, its neighbour takes the room. The last pane stays."
  def close(%{"a" => %{"id" => id}, "b" => other}, id), do: other
  def close(%{"b" => %{"id" => id}, "a" => other}, id), do: other

  def close(%{"a" => a, "b" => b} = node, id),
    do: %{node | "a" => close(a, id), "b" => close(b, id)}

  def close(leaf, _id), do: leaf

  def put(tree, id, changes), do: update(tree, id, &Map.merge(&1, changes))

  def resize(tree, id, ratio) do
    ratio = ratio |> max(@min) |> min(1 - @min)

    update(tree, id, fn
      %{"ratio" => _} = node -> %{node | "ratio" => ratio}
      leaf -> leaf
    end)
  end

  defp update(%{"id" => id} = node, id, fun), do: fun.(node)

  defp update(%{"a" => a, "b" => b} = node, id, fun),
    do: %{node | "a" => update(a, id, fun), "b" => update(b, id, fun)}

  defp update(leaf, _id, _fun), do: leaf

  defp max_id(%{"a" => a, "b" => b, "id" => id}), do: Enum.max([id, max_id(a), max_id(b)])
  defp max_id(%{"id" => id}), do: id

  @doc """
  Positions in percent of the screen: `{panes, dividers}`, each a list of
  `{node, {x, y, width, height}}`. Panes are ordered by id, so that resizing and
  splitting never moves one in the page (which would restart its box).
  """
  def rects(tree) do
    {panes, dividers} = walk(tree, {0.0, 0.0, 100.0, 100.0})
    {Enum.sort_by(panes, fn {node, _} -> node["id"] end), dividers}
  end

  defp walk(%{"a" => a, "b" => b, "dir" => dir, "ratio" => r} = node, {x, y, w, h} = rect) do
    {first, second} =
      case dir do
        "row" -> {{x, y, w * r, h}, {x + w * r, y, w * (1 - r), h}}
        "col" -> {{x, y, w, h * r}, {x, y + h * r, w, h * (1 - r)}}
      end

    {panes_a, dividers_a} = walk(a, first)
    {panes_b, dividers_b} = walk(b, second)
    {panes_a ++ panes_b, [{node, rect} | dividers_a ++ dividers_b]}
  end

  defp walk(leaf, rect), do: {[{leaf, rect}], []}
end
