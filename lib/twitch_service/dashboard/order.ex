defmodule TwitchService.Dashboard.Order do
  @moduledoc """
  A user chosen order of names, of which only some may be present at a time.
  Names never ordered go last, alphabetically.
  """

  def sort(names, order) do
    position = order |> Enum.with_index() |> Map.new()
    Enum.sort_by(names, &{Map.get(position, &1, length(order)), &1})
  end

  @doc "The new order after moving `name` one place (-1 or 1) among the `visible` ones."
  def move(order, visible, name, step) when step in [-1, 1] do
    visible = sort(visible, order)
    full = order ++ (visible -- order)

    with index when is_integer(index) <- Enum.find_index(visible, &(&1 == name)),
         other when index + step >= 0 and is_binary(other) <- Enum.at(visible, index + step) do
      Enum.map(full, fn
        ^name -> other
        ^other -> name
        entry -> entry
      end)
    else
      _ -> full
    end
  end
end
