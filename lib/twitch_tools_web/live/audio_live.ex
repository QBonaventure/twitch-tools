defmodule TwitchToolsWeb.AudioLive do
  @moduledoc "Dashboard screen for the audio outputs and the base volume."
  use TwitchToolsWeb, :live_view

  alias TwitchService.Audio

  @impl true
  def mount(_params, _session, socket) do
    socket =
      assign(socket,
        page_title: "Audio outputs",
        base_volume: Audio.base_volume(),
        outputs: [],
        status: :loading
      )

    {:ok, if(connected?(socket), do: load_outputs(socket), else: socket)}
  end

  @impl true
  def handle_event("base_volume", %{"volume" => volume}, socket) do
    with {volume, ""} <- Integer.parse(volume),
         :ok <- Audio.set_base_volume(volume) do
      {:noreply, assign(socket, base_volume: volume)}
    else
      _ -> {:noreply, socket}
    end
  end

  def handle_event("refresh", _params, socket) do
    {:noreply, socket |> assign(status: :loading) |> load_outputs()}
  end

  def handle_event("toggle", %{"id" => id}, socket) do
    update_output(socket, id, &Audio.set_enabled(&1, not &1.enabled))
  end

  def handle_event("rename", %{"device" => id, "label" => label}, socket) do
    update_output(socket, id, &Audio.set_label(&1, label))
  end

  def handle_event("test", %{"id" => id}, socket) do
    with %{} <- find_output(socket, id),
         :ok <- Audio.test_output(id) do
      {:noreply, socket}
    else
      _ -> {:noreply, put_flash(socket, :error, "Could not play the test sound.")}
    end
  end

  @impl true
  def handle_async(:outputs, {:ok, {:ok, outputs}}, socket) do
    {:noreply, assign(socket, outputs: outputs, status: :ok)}
  end

  def handle_async(:outputs, {:ok, {:error, reason}}, socket) do
    {:noreply, assign(socket, status: {:error, reason})}
  end

  def handle_async(:outputs, {:exit, reason}, socket) do
    {:noreply, assign(socket, status: {:error, reason})}
  end

  defp load_outputs(socket), do: start_async(socket, :outputs, &Audio.list_outputs/0)

  # only devices already listed can be changed
  defp find_output(socket, id), do: Enum.find(socket.assigns.outputs, &(&1.id == id))

  defp update_output(socket, id, fun) do
    with %{} = output <- find_output(socket, id),
         {:ok, saved} <- fun.(output) do
      outputs =
        Enum.map(socket.assigns.outputs, fn
          %{id: ^id} = o -> %{o | label: saved.label, enabled: saved.enabled}
          o -> o
        end)

      {:noreply, socket |> clear_flash() |> assign(outputs: outputs)}
    else
      {:error, %Ecto.Changeset{} = changeset} ->
        [{field, {message, _}} | _] = changeset.errors
        {:noreply, put_flash(socket, :error, "#{Phoenix.Naming.humanize(field)} #{message}")}

      nil ->
        {:noreply, socket}
    end
  end

  defp error_text(:player_not_found) do
    "mpv was not found. Install it (on Windows too if this app runs in WSL), " <>
      "add it to the PATH or set MPV_PATH, then restart the app."
  end

  defp error_text(reason), do: "Could not list the audio devices: #{inspect(reason)}"

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.dashboard flash={@flash}>
      <.link href={~p"/dashboard"} class="link">&larr; Games</.link>
      <.header>
        Audio outputs
        <:subtitle>Choose which devices sounds can be sent to, and name them.</:subtitle>
        <:actions>
          <button id="refresh" class="btn btn-ghost btn-sm" phx-click="refresh">
            <.icon name="hero-arrow-path" class="size-4" /> Rescan
          </button>
        </:actions>
      </.header>

      <form id="base-volume" phx-change="base_volume" class="rounded-box bg-base-200 p-4">
        <label for="volume" class="flex justify-between text-sm font-semibold">
          <span>Base volume</span>
          <span class="tabular-nums">{@base_volume}%</span>
        </label>
        <input
          id="volume"
          type="range"
          name="volume"
          min="0"
          max="200"
          value={@base_volume}
          phx-debounce="150"
          class="range range-primary range-sm mt-2 w-full"
        />
        <div class="flex justify-between text-xs opacity-60">
          <span>0</span><span>100</span><span>200</span>
        </div>
      </form>

      <p :if={@status == :loading} class="text-sm opacity-60">Looking for devices…</p>

      <div :if={match?({:error, _}, @status)} role="alert" class="alert alert-error">
        {error_text(elem(@status, 1))}
      </div>

      <p :if={@status == :ok and @outputs == []} class="text-sm opacity-60">
        No audio device found.
      </p>

      <ul class="space-y-2">
        <li
          :for={{output, index} <- Enum.with_index(@outputs)}
          id={"output-#{index}"}
          data-device={output.id}
          class={[
            "flex items-center gap-3 rounded-box border p-3 transition-colors",
            if(output.enabled, do: "border-primary/60", else: "border-base-300")
          ]}
        >
          <input
            type="checkbox"
            class="toggle toggle-primary"
            checked={output.enabled}
            phx-click="toggle"
            phx-value-id={output.id}
            aria-label={"Enable #{output.label || output.name}"}
          />
          <form id={"rename-#{index}"} phx-submit="rename" phx-change="rename" class="min-w-0 flex-1">
            <input type="hidden" name="device" value={output.id} />
            <input
              type="text"
              name="label"
              value={output.label}
              placeholder={output.name}
              maxlength="60"
              phx-debounce="blur"
              autocomplete="off"
              aria-label={"Label for #{output.name}"}
              class="input input-ghost input-sm w-full font-semibold"
            />
            <p class="truncate px-3 text-xs opacity-60">
              {output.name}<span :if={!output.connected} class="text-warning"> · not connected</span>
            </p>
          </form>
          <button
            class="btn btn-ghost btn-sm"
            phx-click="test"
            phx-value-id={output.id}
            disabled={!output.connected}
          >
            <.icon name="hero-speaker-wave" class="size-4" /> Test
          </button>
        </li>
      </ul>
    </Layouts.dashboard>
    """
  end
end
