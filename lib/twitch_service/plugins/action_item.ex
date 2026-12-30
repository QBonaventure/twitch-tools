defmodule TwitchService.Plugins.ActionItem do
  @moduledoc """
  Queue item running a plugin action. Payload:

      %{"connection" => name, "action" => id, "params" => %{...}, "seconds" => 600}

  With `"seconds"`, the item lasts that long and then puts things back as they
  were. Skipping it, or reaching the queue's time limit, restores them too. A
  restart of the app does not.
  """
  use TwitchService.Queues.Item
  require Logger

  alias TwitchService.Plugins

  @impl TwitchService.Queues.Item
  def title(payload, _count) do
    details = payload["params"] |> Map.new() |> Enum.sort() |> Enum.map_join(", ", &describe/1)
    hold = if held?(payload), do: " for #{round(payload["seconds"])}s", else: ""
    "#{payload["connection"]}: #{payload["action"]} (#{details})#{hold}"
  end

  defp describe({key, value}) when is_boolean(value), do: "#{key}: #{value}"
  defp describe({_key, value}), do: to_string(value)

  @impl TwitchService.Queues.Item
  def validate(%{"connection" => c, "action" => a, "params" => p} = payload)
      when is_binary(c) and is_binary(a) and is_map(p) do
    case payload["seconds"] do
      s when is_nil(s) or (is_number(s) and s >= 0) -> :ok
      _ -> {:error, "seconds must be a positive number"}
    end
  end

  def validate(_payload), do: {:error, "an action needs a connection, an action and params"}

  defp held?(payload), do: is_number(payload["seconds"]) and payload["seconds"] > 0

  @impl true
  def init(job) do
    Process.flag(:trap_exit, true)
    {:ok, %{payload: job.payload, undo: nil}, {:continue, :run}}
  end

  @impl true
  def handle_continue(:run, %{payload: payload} = state) do
    case Plugins.perform(payload["connection"], payload["action"], payload["params"]) do
      {:ok, undo} ->
        if held?(payload) do
          Process.send_after(self(), :restore, round(payload["seconds"] * 1000))
          {:noreply, %{state | undo: undo}}
        else
          {:stop, :normal, state}
        end

      {:error, reason} ->
        {:stop, fail(text(reason)), state}
    end
  end

  @impl true
  def handle_info(:restore, state) do
    case restore(state) do
      :ok -> {:stop, :normal, %{state | undo: nil}}
      {:error, reason} -> {:stop, fail("could not restore: " <> text(reason)), %{state | undo: nil}}
    end
  end

  def handle_info(_other, state), do: {:noreply, state}

  @impl true
  def terminate(_reason, state) do
    with {:error, reason} <- restore(state) do
      Logger.error("Could not restore after a plugin action: #{text(reason)}")
    end
  end

  defp restore(%{undo: nil}), do: :ok

  defp restore(%{undo: {action, params}, payload: payload}) do
    with {:ok, _} <- Plugins.perform(payload["connection"], action, params), do: :ok
  end

  defp text(reason) when is_binary(reason), do: reason
  defp text(reason), do: reason |> to_string() |> String.replace("_", " ")
end
