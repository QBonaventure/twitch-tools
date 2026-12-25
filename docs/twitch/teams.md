## GET https://api.twitch.tv/helix/teams/channel

Gets the list of Twitch teams that the broadcaster is a member of. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose teams you want to get.

### Response 200
- `data` (array of object, required): The list of teams that the broadcaster is a member of. Returns an empty array if the broadcaster is not a member of a team.
  - `broadcaster_id` (string, required): An ID that identifies the broadcaster.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `background_image_url` (string, required): A URL to the team’s background image. This field is **null** if the team does not have a background image set.
  - `banner` (string, required): A URL to the team’s banner. This field is **null** if the team does not have a banner set.
  - `created_at` (string, required): The UTC date and time (in RFC3339 format) of when the team was created.
  - `updated_at` (string, required): The UTC date and time (in RFC3339 format) of the last time the team was updated.
  - `info` (string, required): The team’s description. The description may contain formatting such as Markdown, HTML, newline (\\n) characters, etc.
  - `thumbnail_url` (string, required): A URL to a thumbnail image of the team’s logo.
  - `team_name` (string, required): The team’s name.
  - `team_display_name` (string, required): The team’s display name.
  - `id` (string, required): An ID that identifies the team.

Error codes: 400, 401, 404

## GET https://api.twitch.tv/helix/teams

Gets information about the specified Twitch team. Read More __Authorization:__ Requires an app access token or user access token.

### Parameters
- `name` in `query` (string): The name of the team to get. This parameter and the _id_ parameter are mutually exclusive; you must specify the team’s name or ID but not both.
- `id` in `query` (string): The ID of the team to get. This parameter and the _name_ parameter are mutually exclusive; you must specify the team’s name or ID but not both.

### Response 200
- `data` (array of object, required): A list that contains the single team that you requested.
  - `users` (array of object, required): The list of team members.
    - `user_id` (string, required): An ID that identifies the team member.
    - `user_login` (string, required): The team member’s login name.
    - `user_name` (string, required): The team member’s display name.
  - `background_image_url` (string, required): A URL to the team’s background image. This field is **null** if the team does not have a background image set.
  - `banner` (string, required): A URL to the team’s banner. This field is **null** if the team does not have a banner image set.
  - `created_at` (string, required): The UTC date and time (in RFC3339 format) of when the team was created.
  - `updated_at` (string, required): The UTC date and time (in RFC3339 format) of the last time the team was updated.
  - `info` (string, required): The team’s description. The description may contain formatting such as Markdown, HTML, newline (\\n) characters, etc.
  - `thumbnail_url` (string, required): A URL to a thumbnail image of the team’s logo.
  - `team_name` (string, required): The team’s name.
  - `team_display_name` (string, required): The team’s display name.
  - `id` (string, required): An ID that identifies the team.

Error codes: 400, 401, 404
