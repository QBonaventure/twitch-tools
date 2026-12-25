## GET https://api.twitch.tv/helix/hypetrain/status

Get the status of a Hype Train for the specified broadcaster. __Authorization:__ * Requires an user access token. * Requires OAuth Scope: `channel:read:hype_train`. * Requires that `broadcaster_id` and `user_id` match in the User-Access token.

Scopes listed: channel:read:hype_train

### Parameters
- `broadcaster_id` in `query` (string, required): The User ID of the channel broadcaster.

### Response 200
- `data` (array of object, required): A list that contains information related to the channel’s Hype Train.
  - `current` (object, required): An object describing the current Hype Train. Null if a Hype Train is not active.
    - `id` (string, required): The Hype Train ID.
    - `broadcaster_user_id` (string, required): The broadcaster ID.
    - `broadcaster_user_login` (string, required): The broadcaster login.
    - `broadcaster_user_name` (string, required): The broadcaster display name.
    - `level` (integer, required): The current level of the Hype Train.
    - `total` (integer, required): Total points contributed to the Hype Train.
    - `progress` (integer, required): The number of points contributed to the Hype Train at the current level.
    - `goal` (integer, required): The number of points required to reach the next level.
    - `top_contributions` (array of object, required): The contributors with the most points contributed.
      - `user_id` (string, required): The ID of the user that made the contribution.
      - `user_login` (string, required): The user’s login name.
      - `user_name` (string, required): The user’s display name.
      - `type` (string, required): The type of the Hype Train. Possible values are: * **treasure** * **golden_kappa** * **regular** Learn More Values: "treasure", "golden_kappa", "regular"
      - `total` (integer, required): The total number of points contributed for the type.
      - `shared_train_participants` (array of object, required): A list containing the broadcasters participating in the shared Hype Train. Null if the Hype Train is not shared.
        - `broadcaster_user_id` (string, required): The broadcaster ID.
        - `broadcaster_user_login` (string, required): The broadcaster login.
        - `broadcaster_user_name` (string, required): The broadcaster display name.
      - `started_at` (string, required): The time when the Hype Train started.
      - `expires_at` (string, required): The time when the Hype Train expires. The expiration is extended when the Hype Train reaches a new level.
      - `is_shared_train` (boolean, required): Indicates if the Hype Train is shared. When true, shared_train_participants will contain the list of broadcasters the train is shared with.
- `all_time_high` (object, required): An object with information about the channel’s Hype Train records. Null if a Hype Train has not occurred.
  - `level` (integer, required): The level of the record Hype Train.
  - `total` (integer, required): Total points contributed to the record Hype Train.
  - `achieved_at` (string, required): The time when the record was achieved.
- `shared_all_time_high` (object, required): An object with information about the channel’s shared Hype Train records. Null if a Hype Train has not occurred.
  - `level` (integer, required): The level of the record Hype Train.
  - `total` (integer, required): Total points contributed to the record Hype Train.
  - `achieved_at` (string, required): The time when the record was achieved.

Error codes: 400, 401, 500
