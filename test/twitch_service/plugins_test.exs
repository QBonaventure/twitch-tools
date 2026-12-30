defmodule TwitchService.PluginsTest do
  # the common layer, with a made up plugin: works whatever is installed
  use TwitchTools.DataCase

  alias TwitchService.{Plugins, Queues}

  defmodule Lamp do
    @behaviour TwitchService.Plugins.Plugin

    def id, do: "lamp"
    def name, do: "Lamp"
    def config_fields, do: [%{key: "token", label: "Token", type: :password}]
    def actions, do: [%{id: "set", label: "Set", fields: []}]
    def options(_client, _action, _params), do: %{}

    def start_client(config, owner) do
      {:ok, pid} = Agent.start_link(fn -> "off" end)
      send(owner, {:plugin_connected, pid})
      send(Process.whereis(:plugin_test), {:client, pid, config})
      {:ok, pid}
    end

    def perform(client, "set", %{"to" => to}) do
      previous = Agent.get_and_update(client, &{&1, to})
      send(Process.whereis(:plugin_test), {:lamp, to})
      {:ok, {"set", %{"to" => previous}}}
    end
  end

  setup do
    Process.register(self(), :plugin_test)
    previous = Application.get_env(:twitch_tools, :plugins)
    Application.put_env(:twitch_tools, :plugins, [Lamp])
    on_exit(fn -> Application.put_env(:twitch_tools, :plugins, previous) end)

    Enum.each(TwitchService.Plugins.Supervisor.children(), &start_supervised!/1)
    Enum.each(TwitchService.Queues.Supervisor.children(), &start_supervised!/1)

    attrs = %{"plugin" => "lamp", "name" => "desk", "config" => %{"token" => "s3cret"}}
    {:ok, record} = Plugins.save(nil, attrs)
    assert_receive {:client, client, %{"token" => "s3cret"}}
    %{record: record, client: client}
  end

  defp action(to, seconds) do
    %{"connection" => "desk", "action" => "set", "params" => %{"to" => to}, "seconds" => seconds}
  end

  test "saves secrets encrypted and never lists them", %{record: record} do
    refute record.config["token"] =~ "s3cret"
    assert [%{status: :connected, config: config}] = Plugins.list()
    refute Map.has_key?(config, "token")
  end

  test "a blank password keeps the saved one", %{record: record} do
    {:ok, _} = Plugins.save(record.id, %{"name" => "desk", "config" => %{"token" => ""}})
    assert_receive {:client, _, %{"token" => "s3cret"}}
  end

  test "reconnects when the client dies", %{client: client} do
    Process.exit(client, :kill)
    assert_receive {:client, other, _}, 3000
    assert other != client
  end

  test "a queued action is restored after its time" do
    {:ok, _} = Queues.add("Main", "action", action("red", 0.2))
    assert_receive {:lamp, "red"}
    assert_receive {:lamp, "off"}, 1000
  end

  test "skipping a running action restores too" do
    {:ok, entry} = Queues.add("Main", "action", action("red", 60))
    assert_receive {:lamp, "red"}
    Queues.skip(entry.id)
    assert_receive {:lamp, "off"}
  end

  test "disabled or unknown connections are reported", %{record: record} do
    Plugins.set_enabled(record.id, false)
    assert {:error, :not_connected} = Plugins.perform("desk", "set", %{"to" => "red"})
    assert {:error, :unknown_connection} = Plugins.perform("nope", "set", %{})
  end
end
