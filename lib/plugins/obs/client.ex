defmodule TwitchService.Plugins.Obs.Client do
  @moduledoc "obs-websocket 5 protocol: authentication, requests and events."
  use WebSockex

  # op codes
  @hello 0
  @identify 1
  @identified 2
  @event 5
  @request 6
  @response 7

  # general, scenes, inputs, filters, scene items
  @subscriptions Bitwise.bor(1, Bitwise.bor(4, Bitwise.bor(8, Bitwise.bor(32, 128))))

  def start_link(config, owner) do
    url = "ws://#{config["host"]}:#{config["port"]}"
    state = %{owner: owner, password: config["password"], pending: %{}, next: 0}

    WebSockex.start_link(url, __MODULE__, state,
      socket_connect_timeout: 5_000,
      socket_recv_timeout: 5_000
    )
  end

  @doc "Sends a request and waits for its answer."
  def request(client, type, data \\ %{}, timeout \\ 1_500) do
    ref = Process.monitor(client)
    send(client, {:request, self(), ref, type, data})

    receive do
      {^ref, result} ->
        Process.demonitor(ref, [:flush])
        result

      {:DOWN, ^ref, _, _, _} ->
        {:error, "not connected"}
    after
      timeout ->
        Process.demonitor(ref, [:flush])
        {:error, "OBS did not answer"}
    end
  end

  @impl true
  def handle_frame({:text, text}, state), do: handle_message(Jason.decode!(text), state)
  def handle_frame(_frame, state), do: {:ok, state}

  defp handle_message(%{"op" => @hello, "d" => hello}, state) do
    identify = %{rpcVersion: 1, eventSubscriptions: @subscriptions}

    identify =
      case hello["authentication"] do
        nil ->
          identify

        %{"challenge" => challenge, "salt" => salt} ->
          Map.put(identify, :authentication, auth(state.password || "", salt, challenge))
      end

    {:reply, frame(@identify, identify), state}
  end

  defp handle_message(%{"op" => @identified}, state) do
    send(state.owner, {:plugin_connected, self()})
    {:ok, state}
  end

  defp handle_message(%{"op" => @event, "d" => event}, state) do
    send(state.owner, {:plugin_event, self(), event["eventType"], event["eventData"] || %{}})
    {:ok, state}
  end

  defp handle_message(%{"op" => @response, "d" => response}, state) do
    {waiting, pending} = Map.pop(state.pending, response["requestId"])

    with {from, ref} <- waiting do
      send(from, {ref, result(response)})
    end

    {:ok, %{state | pending: pending}}
  end

  defp handle_message(_other, state), do: {:ok, state}

  @impl true
  def handle_info({:request, from, ref, type, data}, state) do
    id = Integer.to_string(state.next)
    message = %{requestType: type, requestId: id, requestData: data}
    pending = Map.put(state.pending, id, {from, ref})

    {:reply, frame(@request, message), %{state | pending: pending, next: state.next + 1}}
  end

  def handle_info(_other, state), do: {:ok, state}

  # no reconnect here: the connection process starts a new client
  @impl true
  def handle_disconnect(%{reason: reason}, state) do
    send(state.owner, {:plugin_down, self(), describe(reason)})
    {:ok, state}
  end

  defp describe({:remote, 4009, _}), do: "wrong password"
  defp describe({:remote, _code, message}) when message != "", do: message
  defp describe(_), do: "connection closed"

  defp result(%{"requestStatus" => %{"result" => true}} = response),
    do: {:ok, response["responseData"] || %{}}

  defp result(%{"requestStatus" => status}),
    do: {:error, status["comment"] || "OBS refused the request (#{status["code"]})"}

  @doc false
  def auth(password, salt, challenge), do: hash(hash(password <> salt) <> challenge)

  defp hash(value), do: :sha256 |> :crypto.hash(value) |> Base.encode64()

  defp frame(op, data), do: {:text, Jason.encode!(%{op: op, d: data})}
end
