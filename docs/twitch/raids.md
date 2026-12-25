## POST https://api.twitch.tv/helix/raids

Raid another channel by sending the broadcaster’s viewers to the targeted channel. When you call the API from a chat bot or extension, the Twitch UX pops up a window at the top of the chat room that identifies the number of viewers in the raid. The raid occurs when the broadcaster clicks **Raid Now** or after the 90-second countdown expires. To determine whether the raid successfully occurred, you must subscribe to the Channel Raid event. For more information, see Get notified when a raid begins. To cancel a pending raid, use the Cancel a raid endpoint. **Rate Limit**: The limit is 10 requests within a 10-minute window. __Authorization:__ Requires a user access token that includes the **channel:manage:raids** scope.

Scopes listed: channel:manage:raids

### Parameters
- `from_broadcaster_id` in `query` (string): The ID of the broadcaster that’s sending the raiding party. This ID must match the user ID in the user access token.
- `to_broadcaster_id` in `query` (string): The ID of the broadcaster to raid.

### Response 200
- `data` (array of object, required): A list that contains a single object with information about the pending raid.
  - `created_at` (string, required): The UTC date and time, in RFC3339 format, of when the raid was requested.
  - `is_mature` (boolean, required): **IMPORTANT** This field is deprecated and returns only `false`. A Boolean value that indicates whether the channel being raided contains mature content.

Error codes: 400, 401, 404, 409, 429

## DELETE https://api.twitch.tv/helix/raids

Cancel a pending raid. You can cancel a raid at any point up until the broadcaster clicks **Raid Now** in the Twitch UX or the 90-second countdown expires. **Rate Limit**: The limit is 10 requests within a 10-minute window. __Authorization:__ Requires a user access token that includes the **channel:manage:raids** scope.

Scopes listed: channel:manage:raids

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that initiated the raid. This ID must match the user ID in the user access token.

### Response 204

Error codes: 400, 401, 404, 429
