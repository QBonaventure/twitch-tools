defmodule TwitchService.Events do
  @moduledoc "What happened on the channel: follows, subs, raids, cheers, rewards."
  import Ecto.Query

  alias TwitchService.Events.Event
  alias TwitchTools.Repo

  @topic "events"

  def subscribe, do: Phoenix.PubSub.subscribe(TwitchTools.PubSub, @topic)

  @doc "Saves an EventSub notification and tells subscribers. Unknown types are ignored."
  def record(type, event) do
    case describe(type, event) do
      nil ->
        :ignored

      {kind, user, detail} ->
        saved = Repo.insert!(%Event{kind: kind, user_name: user || "Anonymous", detail: detail})
        Phoenix.PubSub.broadcast(TwitchTools.PubSub, @topic, {:stream_event, saved})
    end
  end

  def recent(limit \\ 50) do
    Repo.all(from(e in Event, order_by: [desc: e.id], limit: ^limit))
  end

  @doc false
  def describe("channel.follow", e), do: {"follow", e["user_name"], "followed"}

  # gifted subs are announced by the gift event
  def describe("channel.subscribe", %{"is_gift" => true}), do: nil
  def describe("channel.subscribe", e), do: {"sub", e["user_name"], "subscribed#{tier(e)}"}

  def describe("channel.subscription.gift", e),
    do: {"gift", e["user_name"], "gifted #{e["total"]} sub(s)#{tier(e)}"}

  def describe("channel.subscription.message", e),
    do: {"resub", e["user_name"], "resubscribed for #{e["cumulative_months"]} months#{tier(e)}"}

  def describe("channel.raid", e),
    do: {"raid", e["from_broadcaster_user_name"], "raided with #{e["viewers"]} viewers"}

  def describe("channel.cheer", e), do: {"cheer", e["user_name"], "cheered #{e["bits"]} bits"}

  def describe("channel.channel_points_custom_reward_redemption.add", e),
    do: {"reward", e["user_name"], "redeemed #{get_in(e, ["reward", "title"])}"}

  def describe(_type, _event), do: nil

  defp tier(%{"tier" => tier}) when tier in ["2000", "3000"],
    do: " (tier #{String.first(tier)})"

  defp tier(_), do: ""
end
