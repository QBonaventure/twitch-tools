## GET https://api.twitch.tv/helix/authorization/users

NEW Gets the authorization scopes that the specified user(s) have granted the application. __Authorization:__ Requires an app access token.

### Parameters
- `user_id` in `query` (array of string, required): The ID of the user(s) you want to check authorization for. To specify more than one user, include the user_id parameter for each user to get. For example, `user_id=1234&user_id=5678`. The maximum number of IDs you may specify is 10.

### Response 200
- `data` (array of object, required): List of users and their authorized scopes.
  - `user_id` (string, required): The user’s ID.
  - `user_name` (string, required): The user’s display name.
  - `user_login` (string, required): The user’s login name.
  - `scopes` (array of string, required): An array of all the scopes the user has granted to the client ID.
  - `has_authorized` (boolean, required): A boolean indicating whether or not the specified user has authorized this application.

Error codes: 400, 401, 403, 500
