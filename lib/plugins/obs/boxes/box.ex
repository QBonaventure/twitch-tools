defmodule TwitchService.Plugins.Obs.Box do
  @moduledoc """
  Shared by the OBS boxes: finds the connection, reloads when something changes
  in OBS. A box defines `fetch/2`, returning assigns from a live client.
  """
  alias TwitchService.Plugins
  alias TwitchService.Plugins.Obs.Client

  import Phoenix.Component, only: [assign: 2]

  def mount(socket, module, session, every) do
    id = session["connection"]

    if Phoenix.LiveView.connected?(socket) do
      Plugins.subscribe()
      if every, do: :timer.send_interval(every, :tick)
    end

    name = Enum.find_value(Plugins.list(), &(&1.id == id && &1.name))
    load(assign(socket, id: id, name: name), module)
  end

  def load(socket, module) do
    with id when is_integer(id) <- socket.assigns.id,
         {:ok, TwitchService.Plugins.Obs, client} <- Plugins.client(id) do
      assign(socket, [online: true] ++ module.fetch(client, socket.assigns))
    else
      _ -> assign(socket, online: false)
    end
  end

  def client(socket) do
    with id when is_integer(id) <- socket.assigns.id,
         {:ok, TwitchService.Plugins.Obs, client} <- Plugins.client(id) do
      {:ok, client}
    else
      _ -> :error
    end
  end

  def get(client, request, data \\ %{}) do
    case Client.request(client, request, data) do
      {:ok, response} -> response
      _ -> %{}
    end
  end
end
