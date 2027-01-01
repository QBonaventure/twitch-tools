defmodule TwitchService.DashboardTest do
  use TwitchTools.DataCase

  alias TwitchService.{Dashboard, Events}
  alias TwitchService.Dashboard.Layout

  test "splits, resizes and closes panes" do
    tree = Layout.split(Layout.leaf(1, "chat"), 1, "row")
    assert {[{%{"id" => 1}, {x, _, w, _}}, {%{"id" => 3}, _}], [{%{"id" => 2}, _}]} = Layout.rects(tree)
    assert {x, w} == {0.0, 50.0}

    tree = Layout.resize(tree, 2, 0.99)
    assert tree["ratio"] == 0.9

    assert Layout.close(tree, 3) == Layout.leaf(1, "chat")
    assert Layout.close(Layout.leaf(1), 1) == Layout.leaf(1)
  end

  test "saves the layout" do
    assert Dashboard.load() == Layout.default()
    Dashboard.save(Layout.leaf(1))
    Dashboard.save(Layout.leaf(1, "events"))
    assert Dashboard.load()["box"] == "events"
  end

  test "records what it understands" do
    Events.record("channel.raid", %{"from_broadcaster_user_name" => "Ann", "viewers" => 12})
    Events.record("channel.subscribe", %{"user_name" => "Bob", "is_gift" => true})
    Events.record("channel.unknown", %{})
    assert [%{kind: "raid", user_name: "Ann", detail: "raided with 12 viewers"}] = Events.recent()
  end
end

defmodule TwitchService.Dashboard.OrderTest do
  use ExUnit.Case, async: true

  alias TwitchService.Dashboard.Order

  test "sorts, unknown names last" do
    assert Order.sort(~w(d c b a), ~w(b a)) == ~w(b a c d)
  end

  test "moves among the visible ones, keeping the others in place" do
    order = ~w(mic afk game music)
    assert Order.move(order, ~w(mic game), "game", -1) == ~w(game afk mic music)
    assert Order.move(order, ~w(mic game), "mic", -1) == order
    assert Order.move(order, ~w(mic game), "game", 1) == order
    assert Order.move([], ~w(b a), "b", -1) == ~w(b a)
  end
end
