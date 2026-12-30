defmodule TwitchService.Plugins.ObsTest do
  # against a stand-in speaking the same protocol
  use ExUnit.Case

  alias TwitchService.Plugins.Obs
  alias TwitchService.Plugins.Obs.Client

  defmodule Upgrade do
    @behaviour Plug
    def init(opts), do: opts
    def call(conn, _), do: WebSockAdapter.upgrade(conn, TwitchService.Plugins.ObsTest.FakeObs, %{muted: false}, [])
  end

  defmodule FakeObs do
    @behaviour WebSock

    def init(state) do
      hello = %{op: 0, d: %{rpcVersion: 1, authentication: %{salt: "salt", challenge: "chal"}}}
      {:push, {:text, Jason.encode!(hello)}, state}
    end

    def handle_in({text, _}, state) do
      case Jason.decode!(text) do
        %{"op" => 1, "d" => %{"authentication" => auth}} ->
          if auth == Client.auth("good", "salt", "chal"),
            do: reply(%{op: 2, d: %{}}, state),
            else: {:stop, :normal, {4009, "Authentication failed."}, state}

        %{"op" => 6, "d" => request} ->
          {ok, data, state} = answer(request["requestType"], request["requestData"], state)
          status = %{result: ok, code: if(ok, do: 100, else: 600)}

          d = %{requestId: request["requestId"], requestStatus: status, responseData: data}
          reply(%{op: 7, d: d}, state)
      end
    end

    def handle_info(_, state), do: {:ok, state}

    defp answer("GetInputMute", %{"inputName" => "Mic"}, state),
      do: {true, %{inputMuted: state.muted}, state}

    defp answer("SetInputMute", %{"inputMuted" => muted}, state),
      do: {true, %{}, %{state | muted: muted}}

    defp answer(_, _, state), do: {false, %{}, state}

    defp reply(message, state), do: {:push, {:text, Jason.encode!(message)}, state}
  end

  setup do
    server = start_supervised!({Bandit, plug: Upgrade, port: 0, ip: {127, 0, 0, 1}, startup_log: false})
    {:ok, {_, port}} = ThousandIsland.listener_info(server)
    Process.flag(:trap_exit, true)
    %{config: %{"host" => "127.0.0.1", "port" => port, "password" => "good"}}
  end

  test "authenticates, acts and says how to restore", %{config: config} do
    {:ok, client} = Obs.start_client(config, self())
    assert_receive {:plugin_connected, ^client}

    assert {:ok, {"set_mute", %{"input" => "Mic", "muted" => false} = undo}} =
             Obs.perform(client, "set_mute", %{"input" => "Mic", "muted" => true})

    assert {:ok, {"set_mute", %{"muted" => true}}} = Obs.perform(client, "set_mute", undo)

    assert {:error, "OBS refused" <> _} =
             Obs.perform(client, "set_mute", %{"input" => "Nope", "muted" => true})
  end

  test "reports a wrong password", %{config: config} do
    {:ok, client} = Obs.start_client(%{config | "password" => "bad"}, self())
    assert_receive {:plugin_down, ^client, "wrong password"}
  end
end
