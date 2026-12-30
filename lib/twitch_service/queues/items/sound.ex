defmodule TwitchService.Queues.Items.Sound do
  @moduledoc """
  Plays `"file"` on `"output"` at `"volume"` (see `TwitchService.Audio.play/3`)
  and is done when the sound ends. The same sound waiting twice plays once.
  """
  use TwitchService.Queues.Item

  alias TwitchService.Audio
  alias TwitchService.Audio.Player

  @impl TwitchService.Queues.Item
  def title(%{"file" => file, "output" => output}, count) do
    "#{Path.basename(file)} → #{output}" <> if(count > 1, do: " (×#{count})", else: "")
  end

  @impl TwitchService.Queues.Item
  def validate(%{"file" => file, "output" => output})
      when is_binary(file) and file != "" and is_binary(output) and output != "",
      do: :ok

  def validate(_payload), do: {:error, "a sound needs a file and an output"}

  @impl TwitchService.Queues.Item
  def group_key(%{"file" => file, "output" => output}), do: "#{output}/#{file}"

  @impl true
  def init(job) do
    Process.flag(:trap_exit, true)
    {:ok, %{job: job, port: nil, output: ""}, {:continue, :play}}
  end

  @impl true
  def handle_continue(:play, %{job: %{payload: payload}} = state) do
    case Audio.open(payload["file"], payload["output"], payload["volume"] || 100) do
      {:ok, port} -> {:noreply, %{state | port: port}}
      {:error, reason} -> {:stop, fail(String.replace(to_string(reason), "_", " ")), state}
    end
  end

  @impl true
  def handle_info({port, {:data, text}}, %{port: port} = state) do
    {:noreply, %{state | output: String.slice(state.output <> text, -500, 500)}}
  end

  def handle_info({port, {:exit_status, 0}}, %{port: port} = state),
    do: {:stop, :normal, %{state | port: nil}}

  def handle_info({port, {:exit_status, status}}, %{port: port} = state) do
    message = "player stopped with status #{status}: #{String.trim(state.output)}"
    {:stop, fail(message), %{state | port: nil}}
  end

  def handle_info(_other, state), do: {:noreply, state}

  @impl true
  def terminate(_reason, %{port: nil}), do: :ok
  def terminate(_reason, %{port: port}), do: Player.stop(port)
end
