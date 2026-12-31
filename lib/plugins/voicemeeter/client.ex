defmodule TwitchService.Plugins.Voicemeeter.Client do
  @moduledoc """
  Owns a Windows PowerShell process which holds the Voicemeeter Remote API
  login for the lifetime of the plugin connection.
  """
  use GenServer

  @request_timeout 3_000
  @line_length 16_384

  def start_link(config, owner), do: GenServer.start_link(__MODULE__, {config, owner})

  def request(client, operation, params \\ %{}, timeout \\ @request_timeout) do
    GenServer.call(client, {:request, operation, params}, timeout + 500)
  end

  @impl true
  def init({config, owner}) do
    with {:ok, executable} <- powershell(),
         {:ok, script} <- script_path(),
         {:ok, script} <- windows_path(script) do
      args = [
        "-NoLogo",
        "-NoProfile",
        "-NonInteractive",
        "-ExecutionPolicy",
        "Bypass",
        "-File",
        script,
        config["dll_path"]
      ]

      port =
        Port.open({:spawn_executable, String.to_charlist(executable)}, [
          :binary,
          :exit_status,
          :use_stdio,
          {:line, @line_length},
          {:args, Enum.map(args, &String.to_charlist/1)}
        ])

      {:ok, %{port: port, owner: owner, ready?: false, pending: %{}, next_id: 0}}
    else
      {:error, reason} -> {:stop, reason}
    end
  end

  @impl true
  def handle_call({:request, _operation, _params}, _from, %{ready?: false} = state) do
    {:reply, {:error, "Voicemeeter Remote API is not ready"}, state}
  end

  def handle_call({:request, operation, params}, from, state) do
    id = Integer.to_string(state.next_id)
    request = Map.merge(params, %{"id" => id, "op" => operation})

    if Port.command(state.port, Jason.encode!(request) <> "\n") do
      pending = Map.put(state.pending, id, from)
      {:noreply, %{state | pending: pending, next_id: state.next_id + 1}}
    else
      {:reply, {:error, "could not send a request to Voicemeeter"}, state}
    end
  catch
    :exit, _ -> {:reply, {:error, "Voicemeeter Remote API process is unavailable"}, state}
  end

  @impl true
  def handle_info({port, {:data, {:eol, line}}}, %{port: port} = state) do
    case Jason.decode(line) do
      {:ok, %{"id" => "ready", "ok" => true}} ->
        send(state.owner, {:plugin_connected, self()})
        Process.send_after(self(), :poll, 10)
        {:noreply, %{state | ready?: true}}

      {:ok, %{"id" => "ready", "ok" => false, "error" => reason}} ->
        send(state.owner, {:plugin_down, self(), reason})
        {:stop, :normal, state}

      {:ok, %{"id" => id} = response} ->
        case Map.pop(state.pending, id) do
          {nil, pending} ->
            {:noreply, %{state | pending: pending}}

          {from, pending} ->
            GenServer.reply(from, result(response))
            {:noreply, %{state | pending: pending}}
        end

      {:error, _reason} ->
        {:noreply, state}
    end
  end

  def handle_info(:poll, %{ready?: true} = state) do
    request = Jason.encode!(%{"id" => "poll", "op" => "poll"})

    if Port.command(state.port, request <> "\n") do
      Process.send_after(self(), :poll, 10)
    end

    {:noreply, state}
  end

  def handle_info(:poll, state), do: {:noreply, state}

  def handle_info({port, {:exit_status, status}}, %{port: port} = state) do
    reason = "Voicemeeter Remote API helper exited (#{status})"
    send(state.owner, {:plugin_down, self(), reason})
    {:stop, :normal, state}
  end

  def handle_info(_message, state), do: {:noreply, state}

  @impl true
  def terminate(_reason, %{port: port}) do
    if Port.info(port), do: Port.close(port)
    :ok
  end

  defp result(%{"ok" => true} = response), do: {:ok, Map.drop(response, ["id", "ok"])}
  defp result(%{"error" => reason}), do: {:error, reason}
  defp result(_response), do: {:error, "invalid response from Voicemeeter Remote API helper"}

  defp powershell do
    case Enum.find_value(["powershell.exe", "powershell", "pwsh.exe", "pwsh"], &System.find_executable/1) do
      nil -> {:error, "Windows PowerShell was not found"}
      executable -> {:ok, executable}
    end
  end

  defp script_path do
    path = Application.app_dir(:twitch_tools, "priv/plugins/voicemeeter/remote.ps1")
    if File.regular?(path), do: {:ok, path}, else: {:error, "Voicemeeter Remote API helper script is missing"}
  end

  defp windows_path(path) do
    case System.find_executable("wslpath") do
      nil ->
        {:ok, path}

      executable ->
        case System.cmd(executable, ["-w", path], stderr_to_stdout: true) do
          {converted, 0} -> {:ok, String.trim(converted)}
          {_output, _status} -> {:error, "could not convert the helper path for Windows"}
        end
    end
  end
end
