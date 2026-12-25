## POST https://api.twitch.tv/helix/whispers

Sends a whisper message to the specified user. NOTE: The user sending the whisper must have a verified phone number (see the **Phone Number** setting in your Security and Privacy settings). NOTE: The API may silently drop whispers that it suspects of violating Twitch policies. (The API does not indicate that it dropped the whisper; it returns a 204 status code as if it succeeded.) **Rate Limits**: You may whisper to a maximum of 40 unique recipients per day. Within the per day limit, you may whisper a maximum of 3 whispers per second and a maximum of 100 whispers per minute. __Authorization:__ Requires a user access token that includes the **user:manage:whispers** scope.

Scopes listed: user:manage:whispers

### Parameters
- `from_user_id` in `query` (string, required): The ID of the user sending the whisper. This user must have a verified phone number. This ID must match the user ID in the user access token.
- `to_user_id` in `query` (string, required): The ID of the user to receive the whisper.

### Request body
- `message` (string, required): The whisper message to send. The message must not be empty. The maximum message lengths are: * 500 characters if the user you're sending the message to hasn't whispered you before. * 10,000 characters if the user you're sending the message to has whispered you before. Messages that exceed the maximum length are truncated.

### Response 204

Error codes: 400, 401, 403, 404, 429
