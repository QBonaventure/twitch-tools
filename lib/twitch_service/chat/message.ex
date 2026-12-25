defmodule TwitchService.Chat.Message do
  use Ecto.Schema
  import Ecto.Changeset

  schema "chat_messages" do
    field :twitch_message_id, :string
    field :broadcaster_id, :string
    field :chatter_id, :string
    field :chatter_login, :string
    field :chatter_name, :string
    field :color, :string
    field :text, :string
    field :fragments, {:array, :map}, default: []
    field :badges, {:array, :map}, default: []
    field :message_type, :string, default: "text"
    field :reply, :map
    field :cheer, :map
    field :reward_id, :string
    field :raw, :map
    field :received_at, :utc_datetime_usec

    timestamps(updated_at: false, type: :utc_datetime_usec)
  end

  @fields ~w(twitch_message_id broadcaster_id chatter_id chatter_login chatter_name
             color text fragments badges message_type reply cheer reward_id raw received_at)a
  @required ~w(twitch_message_id broadcaster_id chatter_id chatter_login chatter_name
               text message_type received_at)a

  def changeset(message, attrs) do
    message
    |> cast(attrs, @fields)
    |> validate_required(@required)
    |> unique_constraint(:twitch_message_id)
  end

  @doc "Builds a changeset from the raw EventSub `channel.chat.message` event."
  def from_event(event) do
    attrs = %{
      twitch_message_id: event["message_id"],
      broadcaster_id: event["broadcaster_user_id"],
      chatter_id: event["chatter_user_id"],
      chatter_login: event["chatter_user_login"],
      chatter_name: event["chatter_user_name"],
      color: nonblank(event["color"]),
      text: get_in(event, ["message", "text"]) || "",
      fragments: get_in(event, ["message", "fragments"]) || [],
      badges: event["badges"] || [],
      message_type: event["message_type"] || "text",
      reply: event["reply"],
      cheer: event["cheer"],
      reward_id: event["channel_points_custom_reward_id"],
      raw: event,
      received_at: DateTime.utc_now()
    }

    changeset(%__MODULE__{}, attrs)
  end

  defp nonblank(""), do: nil
  defp nonblank(value), do: value
end
