## GET https://api.twitch.tv/helix/eventsub/conduits

Gets the conduits for a client ID. __Authorization:__ Requires an app access token.

### Response 200
- `data` (array of object, required): List of information about the client’s conduits.
  - `id` (string, required): Conduit ID.
  - `shard_count` (integer, required): Number of shards associated with this conduit.

Error codes: 401

## POST https://api.twitch.tv/helix/eventsub/conduits

Creates a new conduit. __Authorization:__ Requires an app access token.

### Request body
- `shard_count` (integer, required): The number of shards to create for this conduit.

### Response 200
- `data` (array of object, required): List of information about the client’s conduits.
  - `id` (string, required): Conduit ID.
  - `shard_count` (integer, required): Number of shards created for this conduit.

Error codes: 400, 401, 429

## PATCH https://api.twitch.tv/helix/eventsub/conduits

Updates a conduit’s shard count. To delete shards, update the count to a lower number, and the shards above the count will be deleted. For example, if the existing shard count is 100, by resetting shard count to 50, shards 50-99 are disabled. __Authorization:__ Requires an app access token.

### Request body
- `id` (string, required): Conduit ID.
- `shard_count` (integer, required): The new number of shards for this conduit.

### Response 200
- `data` (array of object, required): List of information about the client’s conduits.
  - `id` (string, required): Conduit ID.
  - `shard_count` (integer, required): Number of shards associated with this conduit after the update.

Error codes: 400, 401, 404

## DELETE https://api.twitch.tv/helix/eventsub/conduits

Deletes a specified conduit. Note that it may take some time for Eventsub subscriptions on a deleted conduit to show as disabled when calling Get Eventsub Subscriptions. __Authorization:__ Requires an app access token.

### Parameters
- `id` in `query` (string, required): Conduit ID.

### Response 204

Error codes: 400, 401, 404

## GET https://api.twitch.tv/helix/eventsub/conduits/shards

Gets a lists of all shards for a conduit. __Authorization:__ Requires an app access token.

### Parameters
- `conduit_id` in `query` (string, required): Conduit ID.
- `status` in `query` (string): Status to filter by.
- `after` in `query` (string): The cursor used to get the next page of results. The pagination object in the response contains the cursor’s value.

### Response 200
- `data` (array of object, required): List of information about a conduit's shards.
  - `id` (string, required): Shard ID.
  - `status` (string, required): The shard status. The subscriber receives events only for enabled shards. Possible values are: * enabled — The shard is enabled. * webhook_callback_verification_pending — The shard is pending verification of the specified callback URL. * webhook_callback_verification_failed — The specified callback URL failed verification. * notification_failures_exceeded — The notification delivery failure rate was too high. * websocket_disconnected — The client closed the connection. * websocket_failed_ping_pong — The client failed to respond to a ping message. * websocket_received_inbound_traffic — The client sent a non-pong message. Clients may only send pong messages (and only in response to a ping message). * websocket_internal_error — The Twitch WebSocket server experienced an unexpected error. * websocket_network_timeout — The Twitch WebSocket server timed out writing the message to the client. * websocket_network_error — The Twitch WebSocket server experienced a network error writing the message to the client. * websocket_failed_to_reconnect - The client failed to reconnect to the Twitch WebSocket server within the required time after a Reconnect Message. Values: "enabled", "webhook_callback_verification_pending", "webhook_callback_verification_failed", "notification_failures_exceeded", "websocket_disconnected", "websocket_failed_ping_pong", "websocket_received_inbound_traffic", "websocket_internal_error", "websocket_network_timeout", "websocket_network_error", "websocket_failed_to_reconnect"
  - `transport` (object, required): The transport details used to send the notifications.
    - `method` (string, required): The transport method. Possible values are: * webhook * websocket Values: "webhook", "websocket"
    - `callback` (string): The callback URL where the notifications are sent. Included only if method is set to webhook.
    - `session_id` (string): An ID that identifies the WebSocket that notifications are sent to. Included only if method is set to websocket.
    - `connected_at` (string): The UTC date and time that the WebSocket connection was established. Included only if method is set to websocket.
    - `disconnected_at` (string): The UTC date and time that the WebSocket connection was lost. Included only if method is set to websocket.
- `pagination` (object): Contains information used to page through a list of results. The object is empty if there are no more pages left to page through.
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s after query parameter.

Error codes: 400, 401, 404

## PATCH https://api.twitch.tv/helix/eventsub/conduits/shards

Updates shard(s) for a conduit. You can update up to 100 shards in a single request. **NOTE:** Shard IDs are indexed starting at 0, so a conduit with a `shard_count` of 5 will have shards with IDs 0 through 4. __Authorization:__ Requires an app access token.

### Request body
- `conduit_id` (string, required): Conduit ID.
- `shards` (array of object, required): List of shards to update.
  - `id` (string, required): Shard ID.
  - `transport` (object, required): The transport details that you want Twitch to use when sending you notifications.
    - `method` (string): The transport method. Possible values are: * webhook * websocket Values: "webhook", "websocket"
    - `callback` (string): The callback URL where the notifications are sent. The URL must use the HTTPS protocol and port 443\. See Processing an event. Specify this field only if method is set to webhook. **NOTE:** Redirects are not followed.
    - `secret` (string): The secret used to verify the signature. The secret must be an ASCII string that’s a minimum of 10 characters long and a maximum of 100 characters long. For information about how the secret is used, see Verifying the event message. Specify this field only if method is set to webhook.
    - `session_id` (string): An ID that identifies the WebSocket to send notifications to. When you connect to EventSub using WebSockets, the server returns the ID in the Welcome message. Specify this field only if method is set to websocket.

### Response 202
- `data` (array of object, required): List of successful shard updates.
  - `id` (string, required): Shard ID.
  - `status` (string, required): The shard status. The subscriber receives events only for enabled shards. Possible values are: * enabled — The shard is enabled. * webhook_callback_verification_pending — The shard is pending verification of the specified callback URL. * webhook_callback_verification_failed — The specified callback URL failed verification. * notification_failures_exceeded — The notification delivery failure rate was too high. * websocket_disconnected — The client closed the connection. * websocket_failed_ping_pong — The client failed to respond to a ping message. * websocket_received_inbound_traffic — The client sent a non-pong message. Clients may only send pong messages (and only in response to a ping message). * websocket_internal_error — The Twitch WebSocket server experienced an unexpected error. * websocket_network_timeout — The Twitch WebSocket server timed out writing the message to the client. * websocket_network_error — The Twitch WebSocket server experienced a network error writing the message to the client. * websocket_failed_to_reconnect — The client failed to reconnect to the Twitch WebSocket server within the required time after a Reconnect Message. Values: "enabled", "webhook_callback_verification_pending", "webhook_callback_verification_failed", "notification_failures_exceeded", "websocket_disconnected", "websocket_failed_ping_pong", "websocket_received_inbound_traffic", "websocket_internal_error", "websocket_network_timeout", "websocket_network_error", "websocket_failed_to_reconnect"
  - `transport` (object, required): The transport details used to send the notifications.
    - `method` (string, required): The transport method. Possible values are: * webhook * websocket Values: "webhook", "websocket"
    - `callback` (string): The callback URL where the notifications are sent. Included only if method is set to webhook.
    - `session_id` (string): An ID that identifies the WebSocket that notifications are sent to. Included only if method is set to websocket.
    - `connected_at` (string): The UTC date and time that the WebSocket connection was established. Included only if method is set to websocket.
    - `disconnected_at` (string): The UTC date and time that the WebSocket connection was lost. Included only if method is set to websocket.
- `errors` (array of object, required): List of unsuccessful updates.
  - `id` (string, required): Shard ID.
  - `message` (string, required): The error that occurred while updating the shard. Possible errors: * The length of the string in the secret field is not valid. * The URL in the transport's callback field is not valid. The URL must use the HTTPS protocol and the 443 port number. * The value specified in the method field is not valid. * The callback field is required if you specify the webhook transport method. * The session_id field is required if you specify the WebSocket transport method. * The websocket session is not connected. * The shard id is outside of the conduit's range.
  - `code` (string, required): Error codes used to represent a specific error condition while attempting to update shards.

Error codes: 400, 401, 404

## POST https://api.twitch.tv/helix/eventsub/subscriptions

Creates an EventSub subscription. __Authorization:__ If you use webhooks to receive events, the request must specify an app access token. The request will fail if you use a user access token. If the subscription type requires user authorization, the user must have granted your app (client ID) permissions to receive those events before you subscribe to them. For example, to subscribe to channel.subscribe events, your app must get a user access token that includes the `channel:read:subscriptions` scope, which adds the required permission to your app access token’s client ID. If you use WebSockets to receive events, the request must specify a user access token. The request will fail if you use an app access token. If the subscription type requires user authorization, the token must include the required scope. However, if the subscription type doesn’t include user authorization, the token may include any scopes or no scopes. If you use Conduits to receive events, the request must specify an app access token. The request will fail if you use a user access token.

Scopes listed: channel:read:subscriptions

### Request body
- `type` (string, required): The type of subscription to create. For a list of subscriptions that you can create, see Subscription Types. Set this field to the value in the **Name** column of the Subscription Types table. Values: "automod.message.hold", "automod.message.update", "automod.settings.update", "automod.terms.update", "channel.bits.use", "channel.update", "channel.follow", "channel.ad_break.begin", "channel.chat.clear", "channel.chat.clear_user_messages", "channel.chat.message", "channel.chat.message_delete", "channel.chat.notification", "channel.chat_settings.update", "channel.chat.user_message_hold", "channel.chat.user_message_update", "channel.shared_chat.begin", "channel.shared_chat.update", "channel.shared_chat.end", "channel.subscribe", "channel.subscription.end", "channel.subscription.gift", "channel.subscription.message", "channel.cheer", "channel.raid", "channel.ban", "channel.unban", "channel.unban_request.create", "channel.unban_request.resolve", "channel.moderate", "channel.moderator.add", "channel.moderator.remove", "channel.guest_star_session.begin", "channel.guest_star_session.end", "channel.guest_star_guest.update", "channel.guest_star_settings.update", "channel.channel_points_automatic_reward_redemption.add", "channel.channel_points_custom_reward.add", "channel.channel_points_custom_reward.update", "channel.channel_points_custom_reward.remove", "channel.channel_points_custom_reward_redemption.add", "channel.channel_points_custom_reward_redemption.update", "channel.custom_power_up_redemption.add", "channel.poll.begin", "channel.poll.progress", "channel.poll.end", "channel.prediction.begin", "channel.prediction.progress", "channel.prediction.lock", "channel.prediction.end", "channel.suspicious_user.message", "channel.suspicious_user.update", "channel.vip.add", "channel.vip.remove", "channel.warning.acknowledge", "channel.warning.send", "channel.charity_campaign.donate", "channel.charity_campaign.start", "channel.charity_campaign.progress", "channel.charity_campaign.stop", "conduit.shard.disabled", "drop.entitlement.grant", "extension.bits_transaction.create", "channel.goal.begin", "channel.goal.progress", "channel.goal.end", "channel.hype_train.begin", "channel.hype_train.progress", "channel.hype_train.end", "channel.shield_mode.begin", "channel.shield_mode.end", "channel.shoutout.create", "channel.shoutout.receive", "stream.online", "stream.offline", "user.authorization.grant", "user.authorization.revoke", "user.update", "user.whisper.message"
- `version` (string, required): The version number that identifies the definition of the subscription type that you want the response to use.
- `condition` (object, required): A JSON object that contains the parameter values that are specific to the specified subscription type. For the object’s required and optional fields, see the subscription type’s documentation.
- `transport` (object, required): The transport details that you want Twitch to use when sending you notifications.
  - `method` (string, required): The transport method. Possible values are: * webhook * websocket * conduit Values: "webhook", "websocket", "conduit"
  - `callback` (string): The callback URL where the notifications are sent. The URL must use the HTTPS protocol and port 443\. See Processing an event. Specify this field only if `method` is set to **webhook**. **NOTE**: Redirects are not followed.
  - `secret` (string): The secret used to verify the signature. The secret must be an ASCII string that’s a minimum of 10 characters long and a maximum of 100 characters long. For information about how the secret is used, see Verifying the event message. Specify this field only if `method` is set to **webhook**.
  - `session_id` (string): An ID that identifies the WebSocket to send notifications to. When you connect to EventSub using WebSockets, the server returns the ID in the Welcome message. Specify this field only if `method` is set to **websocket**.
  - `conduit_id` (string): An ID that identifies the conduit to send notifications to. When you create a conduit, the server returns the conduit ID. Specify this field only if `method` is set to **conduit**.

### Response 202
- `data` (array of object, required): A list that contains the single subscription that you created.
  - `id` (string, required): An ID that identifies the subscription.
  - `status` (string, required): The subscription's status. The subscriber receives events only for **enabled** subscriptions. Possible values are: * enabled — The subscription is enabled. * webhook_callback_verification_pending — The subscription is pending verification of the specified callback URL. * webhook_callback_verification_failed — The specified callback URL failed verification. * notification_failures_exceeded — The notification delivery failure rate was too high. * authorization_revoked — The authorization was revoked for one or more users specified in the **Condition** object. * moderator_removed — The moderator that authorized the subscription is no longer one of the broadcaster's moderators. * user_removed — One of the users specified in the **Condition** object was removed. * version_removed — The subscription to subscription type and version is no longer supported. * beta_maintenance — The subscription to the beta subscription type was removed due to maintenance. * websocket_disconnected — The client closed the connection. * websocket_failed_ping_pong — The client failed to respond to a ping message. * websocket_received_inbound_traffic — The client sent a non-pong message. Clients may only send pong messages (and only in response to a ping message). * websocket_connection_unused — The client failed to subscribe to events within the required time. * websocket_internal_error — The Twitch WebSocket server experienced an unexpected error. * websocket_network_timeout — The Twitch WebSocket server timed out writing the message to the client. * websocket_network_error — The Twitch WebSocket server experienced a network error writing the message to the client. Values: "enabled", "webhook_callback_verification_pending", "webhook_callback_verification_failed", "notification_failures_exceeded", "authorization_revoked", "moderator_removed", "user_removed", "version_removed", "beta_maintenance", "websocket_disconnected", "websocket_failed_ping_pong", "websocket_received_inbound_traffic", "websocket_connection_unused", "websocket_internal_error", "websocket_network_timeout", "websocket_network_error"
  - `type` (string, required): The subscription's type. See Subscription Types. Values: "automod.message.hold", "automod.message.update", "automod.settings.update", "automod.terms.update", "channel.bits.use", "channel.update", "channel.follow", "channel.ad_break.begin", "channel.chat.clear", "channel.chat.clear_user_messages", "channel.chat.message", "channel.chat.message_delete", "channel.chat.notification", "channel.chat_settings.update", "channel.chat.user_message_hold", "channel.chat.user_message_update", "channel.shared_chat.begin", "channel.shared_chat.update", "channel.shared_chat.end", "channel.subscribe", "channel.subscription.end", "channel.subscription.gift", "channel.subscription.message", "channel.cheer", "channel.raid", "channel.ban", "channel.unban", "channel.unban_request.create", "channel.unban_request.resolve", "channel.moderate", "channel.moderator.add", "channel.moderator.remove", "channel.guest_star_session.begin", "channel.guest_star_session.end", "channel.guest_star_guest.update", "channel.guest_star_settings.update", "channel.channel_points_automatic_reward_redemption.add", "channel.channel_points_custom_reward.add", "channel.channel_points_custom_reward.update", "channel.channel_points_custom_reward.remove", "channel.channel_points_custom_reward_redemption.add", "channel.channel_points_custom_reward_redemption.update", "channel.custom_power_up_redemption.add", "channel.poll.begin", "channel.poll.progress", "channel.poll.end", "channel.prediction.begin", "channel.prediction.progress", "channel.prediction.lock", "channel.prediction.end", "channel.suspicious_user.message", "channel.suspicious_user.update", "channel.vip.add", "channel.vip.remove", "channel.warning.acknowledge", "channel.warning.send", "channel.charity_campaign.donate", "channel.charity_campaign.start", "channel.charity_campaign.progress", "channel.charity_campaign.stop", "conduit.shard.disabled", "drop.entitlement.grant", "extension.bits_transaction.create", "channel.goal.begin", "channel.goal.progress", "channel.goal.end", "channel.hype_train.begin", "channel.hype_train.progress", "channel.hype_train.end", "channel.shield_mode.begin", "channel.shield_mode.end", "channel.shoutout.create", "channel.shoutout.receive", "stream.online", "stream.offline", "user.authorization.grant", "user.authorization.revoke", "user.update", "user.whisper.message"
  - `version` (string, required): The version number that identifies this definition of the subscription's data.
  - `condition` (object, required): The subscription's parameter values. This is a string-encoded JSON object whose contents are determined by the subscription type.
  - `created_at` (string, required): The date and time (in RFC3339 format) of when the subscription was created.
  - `transport` (object, required): The transport details used to send the notifications.
    - `method` (string, required): The transport method. Possible values are: * webhook * websocket Values: "webhook", "websocket"
    - `callback` (string): The callback URL where the notifications are sent. Included only if `method` is set to **webhook**.
    - `session_id` (string): An ID that identifies the WebSocket that notifications are sent to. Included only if `method` is set to **websocket**.
    - `connected_at` (string): The UTC date and time that the WebSocket connection was established. Included only if `method` is set to **websocket**.
    - `disconnected_at` (string): The UTC date and time that the WebSocket connection was lost. Included only if `method` is set to **websocket**.
  - `cost` (integer, required): The amount that the subscription counts against your limit. Learn More
- `total` (integer, required): The total number of subscriptions you’ve created.
- `total_cost` (integer, required): The sum of all of your subscription costs. Learn More
- `max_total_cost` (integer, required): The maximum total cost that you’re allowed to incur for all subscriptions you create.

Error codes: 400, 401, 403, 409, 410, 429

## DELETE https://api.twitch.tv/helix/eventsub/subscriptions

Deletes an EventSub subscription. __Authorization:__ If you use webhooks to receive events, the request must specify an app access token. The request will fail if you use a user access token. If you use WebSockets to receive events, the request must specify a user access token. The request will fail if you use an app access token. The token may include any scopes.

### Parameters
- `id` in `query` (string, required): The ID of the subscription to delete.

### Response 204

Error codes: 400, 401, 404

## GET https://api.twitch.tv/helix/eventsub/subscriptions

Gets a list of EventSub subscriptions that the client in the access token created. __Authorization:__ If you use Webhooks or Conduits to receive events, the request must specify an app access token. The request will fail if you use a user access token. If you use WebSockets to receive events, the request must specify a user access token. The request will fail if you use an app access token. The token may include any scopes. __Request Query Parameters:__ Use the _status_, _type_, _user_id_, _subscription_id_, and _conduit_id_ query parameters to filter the list of subscriptions that are returned. The filters are mutually exclusive; the request fails if you specify more than one filter.

### Parameters
- `status` in `query` (string): Filter subscriptions by its status. Possible values are: * enabled — The subscription is enabled. * webhook_callback_verification_pending — The subscription is pending verification of the specified callback URL. * webhook_callback_verification_failed — The specified callback URL failed verification. * notification_failures_exceeded — The notification delivery failure rate was too high. * authorization_revoked — The authorization was revoked for one or more users specified in the **Condition** object. * moderator_removed — The moderator that authorized the subscription is no longer one of the broadcaster's moderators. * user_removed — One of the users specified in the **Condition** object was removed. * chat_user_banned - The user specified in the **Condition** object was banned from the broadcaster's chat. * version_removed — The subscription to subscription type and version is no longer supported. * beta_maintenance — The subscription to the beta subscription type was removed due to maintenance. * websocket_disconnected — The client closed the connection. * websocket_failed_ping_pong — The client failed to respond to a ping message. * websocket_received_inbound_traffic — The client sent a non-pong message. Clients may only send pong messages (and only in response to a ping message). * websocket_connection_unused — The client failed to subscribe to events within the required time. * websocket_internal_error — The Twitch WebSocket server experienced an unexpected error. * websocket_network_timeout — The Twitch WebSocket server timed out writing the message to the client. * websocket_network_error — The Twitch WebSocket server experienced a network error writing the message to the client. * websocket_failed_to_reconnect - The client failed to reconnect to the Twitch WebSocket server within the required time after a Reconnect Message. * conduit_deleted - The conduit associated with the subscription was deleted. Values: "enabled", "webhook_callback_verification_pending", "webhook_callback_verification_failed", "notification_failures_exceeded", "authorization_revoked", "moderator_removed", "user_removed", "chat_user_banned", "version_removed", "beta_maintenance", "websocket_disconnected", "websocket_failed_ping_pong", "websocket_received_inbound_traffic", "websocket_connection_unused", "websocket_internal_error", "websocket_network_timeout", "websocket_network_error", "websocket_failed_to_reconnect", "conduit_deleted"
- `type` in `query` (string): Filter subscriptions by subscription type. For a list of subscription types, see Subscription Types. Values: "automod.message.hold", "automod.message.update", "automod.settings.update", "automod.terms.update", "channel.bits.use", "channel.update", "channel.follow", "channel.ad_break.begin", "channel.chat.clear", "channel.chat.clear_user_messages", "channel.chat.message", "channel.chat.message_delete", "channel.chat.notification", "channel.chat_settings.update", "channel.chat.user_message_hold", "channel.chat.user_message_update", "channel.shared_chat.begin", "channel.shared_chat.update", "channel.shared_chat.end", "channel.subscribe", "channel.subscription.end", "channel.subscription.gift", "channel.subscription.message", "channel.cheer", "channel.raid", "channel.ban", "channel.unban", "channel.unban_request.create", "channel.unban_request.resolve", "channel.moderate", "channel.moderator.add", "channel.moderator.remove", "channel.guest_star_session.begin", "channel.guest_star_session.end", "channel.guest_star_guest.update", "channel.guest_star_settings.update", "channel.channel_points_automatic_reward_redemption.add", "channel.channel_points_custom_reward.add", "channel.channel_points_custom_reward.update", "channel.channel_points_custom_reward.remove", "channel.channel_points_custom_reward_redemption.add", "channel.channel_points_custom_reward_redemption.update", "channel.custom_power_up_redemption.add", "channel.poll.begin", "channel.poll.progress", "channel.poll.end", "channel.prediction.begin", "channel.prediction.progress", "channel.prediction.lock", "channel.prediction.end", "channel.suspicious_user.message", "channel.suspicious_user.update", "channel.vip.add", "channel.vip.remove", "channel.warning.acknowledge", "channel.warning.send", "channel.charity_campaign.donate", "channel.charity_campaign.start", "channel.charity_campaign.progress", "channel.charity_campaign.stop", "conduit.shard.disabled", "drop.entitlement.grant", "extension.bits_transaction.create", "channel.goal.begin", "channel.goal.progress", "channel.goal.end", "channel.hype_train.begin", "channel.hype_train.progress", "channel.hype_train.end", "channel.shield_mode.begin", "channel.shield_mode.end", "channel.shoutout.create", "channel.shoutout.receive", "stream.online", "stream.offline", "user.authorization.grant", "user.authorization.revoke", "user.update", "user.whisper.message"
- `user_id` in `query` (string): Filter subscriptions by user ID. The response contains subscriptions where this ID matches a user ID that you specified in the **Condition** object when you created the subscription.
- `subscription_id` in `query` (string): Returns an array with the subscription matching the ID (as long as it is owned by the client making the request), or an empty array if there is no matching subscription.
- `conduit_id` in `query` (string): Filter subscriptions by conduit ID.
- `after` in `query` (string): The cursor used to get the next page of results. The `pagination` object in the response contains the cursor’s value.

### Response 200
- `data` (array of object, required): The list of subscriptions. The list is ordered by the oldest subscription first. The list is empty if the client hasn't created subscriptions or there are no subscriptions that match the specified filter criteria.
  - `id` (string, required): An ID that identifies the subscription.
  - `status` (string, required): The subscription's status. The subscriber receives events only for **enabled** subscriptions. Possible values are: * enabled — The subscription is enabled. * webhook_callback_verification_pending — The subscription is pending verification of the specified callback URL. * webhook_callback_verification_failed — The specified callback URL failed verification. * notification_failures_exceeded — The notification delivery failure rate was too high. * authorization_revoked — The authorization was revoked for one or more users specified in the **Condition** object. * moderator_removed — The moderator that authorized the subscription is no longer one of the broadcaster's moderators. * user_removed — One of the users specified in the **Condition** object was removed. * version_removed — The subscription to subscription type and version is no longer supported. * beta_maintenance — The subscription to the beta subscription type was removed due to maintenance. * websocket_disconnected — The client closed the connection. * websocket_failed_ping_pong — The client failed to respond to a ping message. * websocket_received_inbound_traffic — The client sent a non-pong message. Clients may only send pong messages (and only in response to a ping message). * websocket_connection_unused — The client failed to subscribe to events within the required time. * websocket_internal_error — The Twitch WebSocket server experienced an unexpected error. * websocket_network_timeout — The Twitch WebSocket server timed out writing the message to the client. * websocket_network_error — The Twitch WebSocket server experienced a network error writing the message to the client. Values: "enabled", "webhook_callback_verification_pending", "webhook_callback_verification_failed", "notification_failures_exceeded", "authorization_revoked", "moderator_removed", "user_removed", "version_removed", "beta_maintenance", "websocket_disconnected", "websocket_failed_ping_pong", "websocket_received_inbound_traffic", "websocket_connection_unused", "websocket_internal_error", "websocket_network_timeout", "websocket_network_error"
  - `type` (string, required): The subscription's type. See Subscription Types. Values: "automod.message.hold", "automod.message.update", "automod.settings.update", "automod.terms.update", "channel.bits.use", "channel.update", "channel.follow", "channel.ad_break.begin", "channel.chat.clear", "channel.chat.clear_user_messages", "channel.chat.message", "channel.chat.message_delete", "channel.chat.notification", "channel.chat_settings.update", "channel.chat.user_message_hold", "channel.chat.user_message_update", "channel.shared_chat.begin", "channel.shared_chat.update", "channel.shared_chat.end", "channel.subscribe", "channel.subscription.end", "channel.subscription.gift", "channel.subscription.message", "channel.cheer", "channel.raid", "channel.ban", "channel.unban", "channel.unban_request.create", "channel.unban_request.resolve", "channel.moderate", "channel.moderator.add", "channel.moderator.remove", "channel.guest_star_session.begin", "channel.guest_star_session.end", "channel.guest_star_guest.update", "channel.guest_star_settings.update", "channel.channel_points_automatic_reward_redemption.add", "channel.channel_points_custom_reward.add", "channel.channel_points_custom_reward.update", "channel.channel_points_custom_reward.remove", "channel.channel_points_custom_reward_redemption.add", "channel.channel_points_custom_reward_redemption.update", "channel.custom_power_up_redemption.add", "channel.poll.begin", "channel.poll.progress", "channel.poll.end", "channel.prediction.begin", "channel.prediction.progress", "channel.prediction.lock", "channel.prediction.end", "channel.suspicious_user.message", "channel.suspicious_user.update", "channel.vip.add", "channel.vip.remove", "channel.warning.acknowledge", "channel.warning.send", "channel.charity_campaign.donate", "channel.charity_campaign.start", "channel.charity_campaign.progress", "channel.charity_campaign.stop", "conduit.shard.disabled", "drop.entitlement.grant", "extension.bits_transaction.create", "channel.goal.begin", "channel.goal.progress", "channel.goal.end", "channel.hype_train.begin", "channel.hype_train.progress", "channel.hype_train.end", "channel.shield_mode.begin", "channel.shield_mode.end", "channel.shoutout.create", "channel.shoutout.receive", "stream.online", "stream.offline", "user.authorization.grant", "user.authorization.revoke", "user.update", "user.whisper.message"
  - `version` (string, required): The version number that identifies this definition of the subscription's data.
  - `condition` (object, required): The subscription's parameter values. This is a string-encoded JSON object whose contents are determined by the subscription type.
  - `created_at` (string, required): The date and time (in RFC3339 format) of when the subscription was created.
  - `transport` (object, required): The transport details used to send the notifications.
    - `method` (string, required): The transport method. Possible values are: * webhook * websocket Values: "webhook", "websocket"
    - `callback` (string): The callback URL where the notifications are sent. Included only if `method` is set to **webhook**.
    - `session_id` (string): An ID that identifies the WebSocket that notifications are sent to. Included only if `method` is set to **websocket**.
    - `connected_at` (string): The UTC date and time that the WebSocket connection was established. Included only if `method` is set to **websocket**.
    - `disconnected_at` (string): The UTC date and time that the WebSocket connection was lost. Included only if `method` is set to **websocket**.
  - `cost` (integer, required): The amount that the subscription counts against your limit. Learn More
- `total` (integer, required): The total number of subscriptions that you've created.
- `total_cost` (integer, required): The sum of all of your subscription costs. Learn More
- `max_total_cost` (integer, required): The maximum total cost that you're allowed to incur for all subscriptions that you create.
- `pagination` (object): An object that contains the cursor used to get the next page of subscriptions. The object is empty if there are no more pages to get. The number of subscriptions returned per page is undertermined.
  - `cursor` (string): The cursor value that you set the _after_ query parameter to.

Error codes: 400, 401
