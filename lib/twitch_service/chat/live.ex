defmodule TwitchService.Chat.Live do
  @moduledoc """
  Tiny in-process pub/sub for freshly stored chat messages, built on `Registry`
  (no extra dependency). Add `TwitchService.Chat.Live` to your supervision tree
  before the Broker.

  Anything can `subscribe/0` and will then receive `{:chat_message, message}`
  for every newly stored message (the overlay does this per connected viewer).
  """

  @registry TwitchService.Chat.Registry

  def child_spec(_opts), do: Registry.child_spec(keys: :duplicate, name: @registry)

  @doc "Subscribes the calling process."
  def subscribe do
    {:ok, _} = Registry.register(@registry, :chat, nil)
    :ok
  end

  @doc "Sends `{:chat_message, message}` to every subscriber."
  def broadcast(message) do
    Registry.dispatch(@registry, :chat, fn entries ->
      for {pid, _} <- entries, do: send(pid, {:chat_message, message})
    end)
  end

  @doc "Tells every subscriber that the overlay stylesheet changed."
  def broadcast_css(version) do
    Registry.dispatch(@registry, :chat, fn entries ->
      for {pid, _} <- entries, do: send(pid, {:css_changed, version})
    end)
  end
end
