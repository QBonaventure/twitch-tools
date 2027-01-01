defmodule TwitchService.Plugins.Obs.Boxes.MetersTest do
  use ExUnit.Case, async: true

  alias TwitchService.Plugins.Obs.Boxes.Meters

  test "one bar for identical channels, two once they differ, in dB" do
    assert {[{"mic", 1}, {"music", 2}, {"off", 1}], levels} =
             Meters.read([{"mic", [1.0, 1.0]}, {"music", [1.0, 0.1]}, {"off", []}], %{})

    assert levels == %{"mic" => [0.0], "music" => [0.0, -20.0], "off" => [-60.0]}
  end

  test "a stereo input keeps its two bars" do
    assert {[{"music", 2}], %{"music" => [-20.0, -20.0]}} =
             Meters.read([{"music", [0.1, 0.1]}], %{"music" => 2})

    assert {[{"music", 2}], %{"music" => [-60.0, -60.0]}} =
             Meters.read([{"music", []}], %{"music" => 2})
  end
end
