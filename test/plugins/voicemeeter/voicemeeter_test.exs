defmodule TwitchService.Plugins.VoicemeeterTest do
  use ExUnit.Case, async: true

  alias TwitchService.Plugins.Voicemeeter

  defmodule FakeClient do
    use GenServer

    def start_link(opts), do: GenServer.start_link(__MODULE__, opts)

    @impl true
    def init(opts), do: {:ok, opts}

    @impl true
    def handle_call({:request, "status", _params}, _from, state) do
      {:reply, {:ok, %{"running" => true, "type" => state.type}}, state}
    end

    def handle_call({:request, "get", %{"parameter" => parameter}}, _from, state) do
      {:reply, {:ok, %{"value" => Map.fetch!(state.values, parameter)}}, state}
    end

    def handle_call({:request, "set", %{"parameter" => parameter, "value" => value}}, _from, state) do
      values = Map.put(state.values, parameter, value)
      {:reply, {:ok, %{}}, %{state | values: values}}
    end
  end

  test "mutes a strip and returns the previous state for restoration" do
    client =
      start_supervised!({
        FakeClient,
        type: 2,
        values: %{"Strip[0].Mute" => 0.0}
      })

    params = %{"strip" => "0", "muted" => true}

    assert {:ok, {"set_strip_mute", %{"strip" => "0", "muted" => false}}} =
             Voicemeeter.perform(client, "set_strip_mute", params)

    assert {:ok, {"set_strip_mute", %{"strip" => "0", "muted" => true}}} =
             Voicemeeter.perform(client, "set_strip_mute", %{"strip" => "0", "muted" => false})
  end

  test "offers only strips available in the connected edition" do
    client = start_supervised!({FakeClient, type: 1, values: %{}})

    assert %{"strip" => ["0", "1", "2"]} =
             Voicemeeter.options(client, "set_strip_mute", %{})
  end

  test "rejects a strip outside the connected edition" do
    client = start_supervised!({FakeClient, type: 1, values: %{}})

    assert {:error, "invalid strip"} =
             Voicemeeter.perform(client, "set_strip_mute", %{"strip" => "3", "muted" => true})
  end
end
