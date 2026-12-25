## GET https://api.twitch.tv/helix/shared_chat/session

Retrieves the active shared chat session for a channel. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `broadcaster_id` in `query` (string, required): The User ID of the channel broadcaster.

### Response 200
- `data` (array of object, required): 
  - `session_id` (string, required): The unique identifier for the shared chat session.
  - `host_broadcaster_id` (string, required): The User ID of the host channel.
  - `participants` (array of object, required): The list of participants in the session.
    - `broadcaster_id` (string, required): The User ID of the participant channel.
  - `created_at` (string, required): The UTC date and time (in RFC3339 format) for when the session was created.
  - `updated_at` (string, required): The UTC date and time (in RFC3339 format) for when the session was last updated.

Error codes: 400, 401, 500
