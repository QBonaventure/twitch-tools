## POST https://api.twitch.tv/helix/channels/commercial

Starts a commercial on the specified channel. **NOTE**: Only partners and affiliates may run commercials and they must be streaming live at the time. **NOTE**: Only the broadcaster may start a commercial; the broadcaster’s editors and moderators may not start commercials on behalf of the broadcaster. __Authorization:__ Requires one of the following: * A user access token that includes the **channel:edit:commercial** scope. * An app access token where the application, through a prior authorization, has the **channel:edit:commercial** scope for the user represented by the `broadcaster_id` query parameter.

Scopes listed: channel:edit:commercial

### Request body
- `broadcaster_id` (string, required): The ID of the partner or affiliate broadcaster that wants to run the commercial. This ID must match the user ID found in the OAuth token.
- `length` (integer, required): The length of the commercial to run, in seconds. Twitch tries to serve a commercial that’s the requested length, but it may be shorter or longer. The maximum length you should request is 180 seconds.

### Response 200
- `data` (array of object, required): An array that contains a single object with the status of your start commercial request.
  - `length` (integer, required): The length of the commercial you requested. If you request a commercial that’s longer than 180 seconds, the API uses 180 seconds.
  - `message` (string, required): A message that indicates whether Twitch was able to serve an ad.
  - `retry_after` (integer, required): The number of seconds you must wait before running another commercial.

Error codes: 400, 401, 404, 429

## GET https://api.twitch.tv/helix/channels/ads

This endpoint returns ad schedule related information, including snooze, when the last ad was run, when the next ad is scheduled, and if the channel is currently in pre-roll free time. Note that a new ad cannot be run until 8 minutes after running a previous ad. __Authorization:__ Requires one of the following: * A user access token that includes the **channel:read:ads** scope. The user ID associated with the token must match the `broadcaster_id` in the query parameter. * An app access token where the application, through a prior authorization, has the **channel:read:ads** scope for the user represented by the `broadcaster_id` query parameter.

Scopes listed: channel:read:ads

### Parameters
- `broadcaster_id` in `query` (string, required): Provided `broadcaster_id` must match the `user_id` in the auth token.

### Response 200
- `data` (array of object, required): A list that contains information related to the channel’s ad schedule.
  - `snooze_count` (integer, required): The number of snoozes available for the broadcaster.
  - `snooze_refresh_at` (integer, required): The UTC timestamp when the broadcaster will gain an additional snooze, in RFC3339 format. Can be `0`.
  - `next_ad_at` (integer, required): The UTC timestamp of the broadcaster’s next scheduled ad, in RFC3339 format. `0` if the channel has no ad scheduled or is not live.
  - `duration` (integer, required): The length in seconds of the scheduled upcoming ad break.
  - `last_ad_at` (integer, required): The UTC timestamp of the broadcaster’s last ad-break, in RFC3339 format. Empty if the channel has not run an ad or is not live.
  - `preroll_free_time` (integer, required): The amount of pre-roll free time remaining for the channel in seconds. Returns 0 if they are currently not pre-roll free.

Error codes: 400, 500

## POST https://api.twitch.tv/helix/channels/ads/schedule/snooze

If available, pushes back the timestamp of the upcoming automatic mid-roll ad by 5 minutes. This endpoint duplicates the snooze functionality in the creator dashboard’s Ads Manager. __Authorization:__ Requires one of the following: * A user access token that includes the **channel:manage:ads** scope. The user ID associated with the token must match the `broadcaster_id` in the query parameter. * An app access token where the application, through a prior authorization, has the **channel:manage:ads** scope for the user represented by the `broadcaster_id` query parameter.

Scopes listed: channel:manage:ads

### Parameters
- `broadcaster_id` in `query` (string, required): Provided `broadcaster_id` must match the `user_id` in the auth token.

### Response 200
- `data` (array of object, required): A list that contains information about the channel’s snoozes and next upcoming ad after successfully snoozing.
  - `snooze_count` (integer, required): The number of snoozes available for the broadcaster.
  - `snooze_refresh_at` (integer, required): The UTC timestamp when the broadcaster will gain an additional snooze, in RFC3339 format. Can be `0`.
  - `next_ad_at` (integer, required): The UTC timestamp of the broadcaster’s next scheduled ad, in RFC3339 format. `0` if the channel has no ad scheduled or is not live.

Error codes: 400, 429, 500

## GET https://api.twitch.tv/helix/channels

Gets information about one or more channels. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `broadcaster_id` in `query` (array of string, required): The ID of the broadcaster whose channel you want to get. To specify more than one ID, include this parameter for each broadcaster you want to get. For example, `broadcaster_id=1234&broadcaster_id=5678`. You may specify a maximum of 100 IDs. The API ignores duplicate IDs and IDs that are not found.

### Response 200
- `data` (array of object, required): A list that contains information about the specified channels. The list is empty if the specified channels weren’t found.
  - `broadcaster_id` (string, required): An ID that uniquely identifies the broadcaster.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `broadcaster_language` (string, required): The broadcaster’s preferred language. The value is an ISO 639-1 two-letter language code (for example, _en_ for English). The value is set to “other” if the language is not a Twitch supported language.
  - `game_name` (string, required): The name of the game that the broadcaster is playing or last played. The value is an empty string if the broadcaster has never played a game.
  - `game_id` (string, required): An ID that uniquely identifies the game that the broadcaster is playing or last played. The value is an empty string if the broadcaster has never played a game.
  - `title` (string, required): The title of the stream that the broadcaster is currently streaming or last streamed. The value is an empty string if the broadcaster has never streamed.
  - `delay` (integer, required): The value of the broadcaster’s stream delay setting, in seconds. This field’s value defaults to zero unless 1) the request specifies a user access token, 2) the ID in the _broadcaster_id_ query parameter matches the user ID in the access token, and 3) the broadcaster has partner status and they set a non-zero stream delay value.
  - `tags` (array of string, required): The tags applied to the channel.
  - `content_classification_labels` (array of string, required): The CCLs applied to the channel.
  - `is_branded_content` (boolean, required): Boolean flag indicating if the channel has branded content.

Error codes: 400, 401, 429, 500

## PATCH https://api.twitch.tv/helix/channels

Updates a channel’s properties. __Authorization:__ Requires a user access token that includes the **channel:manage:broadcast** scope. __Request Body:__ All fields are optional, but you must specify at least one field.

Scopes listed: channel:manage:broadcast

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose channel you want to update. This ID must match the user ID in the user access token.

### Request body
- `game_id` (string): The ID of the game that the user plays. The game is not updated if the ID isn’t a game ID that Twitch recognizes. To unset this field, use “0” or “” (an empty string).
- `broadcaster_language` (string): The user’s preferred language. Set the value to an ISO 639-1 two-letter language code (for example, _en_ for English). Set to “other” if the user’s preferred language is not a Twitch supported language. The language isn’t updated if the language code isn’t a Twitch supported language.
- `title` (string): The title of the user’s stream. You may not set this field to an empty string.
- `delay` (integer): The number of seconds you want your broadcast buffered before streaming it live. The delay helps ensure fairness during competitive play. Only users with Partner status may set this field. The maximum delay is 900 seconds (15 minutes).
- `tags` (array of string): A list of channel-defined tags to apply to the channel. To remove all tags from the channel, set tags to an empty array. Tags help identify the content that the channel streams. Learn More A channel may specify a maximum of 10 tags. Each tag is limited to a maximum of 25 characters and may not be an empty string or contain spaces or special characters.
- `content_classification_labels` (array of object): List of labels that should be set as the Channel’s CCLs. **Note:** To clear CCLs for a channel, set all `is_enabled` for all possible CCLs to `false`
  - `id` (string, required): ID of the Content Classification Labels that must be added/removed from the channel. Can be one of the following values: * DebatedSocialIssuesAndPolitics * DrugsIntoxication * SexualThemes * ViolentGraphic * Gambling * ProfanityVulgarity Values: "DebatedSocialIssuesAndPolitics", "DrugsIntoxication", "SexualThemes", "ViolentGraphic", "Gambling", "ProfanityVulgarity"
  - `is_enabled` (boolean, required): Boolean flag indicating whether the label should be enabled (true) or disabled for the channel.
- `is_branded_content` (boolean): Boolean flag indicating if the channel has branded content.

### Response 204

Error codes: 400, 401, 403, 409, 500

## GET https://api.twitch.tv/helix/channels/editors

Gets the broadcaster’s list editors. __Authorization:__ Requires a user access token that includes the **channel:read:editors** scope.

Scopes listed: channel:read:editors

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the channel. This ID must match the user ID in the access token.

### Response 200
- `data` (array of object, required): A list of users that are editors for the specified broadcaster. The list is empty if the broadcaster doesn’t have editors.
  - `user_id` (string, required): An ID that uniquely identifies a user with editor permissions.
  - `user_name` (string, required): The user’s display name.
  - `created_at` (string, required): The date and time, in RFC3339 format, when the user became one of the broadcaster’s editors.

Error codes: 400, 401

## GET https://api.twitch.tv/helix/channels/followed

Gets a list of broadcasters that the specified user follows. You can also use this endpoint to see whether a user follows a specific broadcaster. __Authorization:__ Requires a user access token that includes the **user:read:follows** scope.

Scopes listed: user:read:follows

### Parameters
- `user_id` in `query` (string, required): A user’s ID. Returns the list of broadcasters that this user follows. This ID must match the user ID in the user OAuth token.
- `broadcaster_id` in `query` (string): A broadcaster’s ID. Use this parameter to see whether the user follows this broadcaster. If specified, the response contains this broadcaster if the user follows them. If not specified, the response contains all broadcasters that the user follows.
- `first` in `query` (integer): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100\. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read more.

### Response 200
- `data` (array of object, required): The list of broadcasters that the user follows. The list is in descending order by `followed_at` (with the most recently followed broadcaster first). The list is empty if the user doesn’t follow anyone.
  - `broadcaster_id` (string, required): An ID that uniquely identifies the broadcaster that this user is following.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `followed_at` (string, required): The UTC timestamp when the user started following the broadcaster.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through. Read more.
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s _after_ query parameter.
- `total` (integer, required): The total number of broadcasters that the user follows. As someone pages through the list, the number may change as the user follows or unfollows broadcasters.

Error codes: 400, 401

## GET https://api.twitch.tv/helix/channels/followers

Gets a list of users that follow the specified broadcaster. You can also use this endpoint to see whether a specific user follows the broadcaster. __Authorization:__ * Requires a user access token that includes the **moderator:read:followers** scope. * The ID in the broadcaster_id query parameter must match the user ID in the access token or the user ID in the access token must be a moderator for the specified broadcaster. This endpoint will return specific follower information only if both of the above are true. If a scope is not provided or the user isn’t the broadcaster or a moderator for the specified channel, only the total follower count will be included in the response.

Scopes listed: moderator:read:followers

### Parameters
- `user_id` in `query` (string): A user’s ID. Use this parameter to see whether the user follows this broadcaster. If specified, the response contains this user if they follow the broadcaster. If not specified, the response contains all users that follow the broadcaster. Using this parameter requires both a user access token with the **moderator:read:followers** scope and the user ID in the access token match the broadcaster_id or be the user ID for a moderator of the specified broadcaster.
- `broadcaster_id` in `query` (string, required): The broadcaster’s ID. Returns the list of users that follow this broadcaster.
- `first` in `query` (integer): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100\. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read more.

### Response 200
- `data` (array of object, required): The list of users that follow the specified broadcaster. The list is in descending order by `followed_at` (with the most recent follower first). The list is empty if nobody follows the broadcaster, the specified `user_id` isn’t in the follower list, the user access token is missing the **moderator:read:followers** scope, or the user isn’t the broadcaster or moderator for the channel.
  - `followed_at` (string, required): The UTC timestamp when the user started following the broadcaster.
  - `user_id` (string, required): An ID that uniquely identifies the user that’s following the broadcaster.
  - `user_login` (string, required): The user’s login name.
  - `user_name` (string, required): The user’s display name.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through. Read more.
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s _after_ query parameter.
- `total` (integer, required): The total number of users that follow this broadcaster. As someone pages through the list, the number of users may change as users follow or unfollow the broadcaster.

Error codes: 400, 401

## GET https://api.twitch.tv/helix/channels/vips

Gets a list of the broadcaster’s VIPs. __Authorization:__ Requires a user access token that includes the **channel:read:vips** scope. If your app also adds and removes VIP status, you can use the **channel:manage:vips** scope instead.

Scopes listed: channel:manage:vips, channel:read:vips

### Parameters
- `user_id` in `query` (array of string): Filters the list for specific VIPs. To specify more than one user, include the _user_id_ parameter for each user to get. For example, `&user_id=1234&user_id=5678`. The maximum number of IDs that you may specify is 100\. Ignores the ID of those users in the list that aren’t VIPs.
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose list of VIPs you want to get. This ID must match the user ID in the access token.
- `first` in `query` (integer): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100\. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): The list of VIPs. The list is empty if the broadcaster doesn’t have VIP users.
  - `user_id` (string, required): An ID that uniquely identifies the VIP user.
  - `user_name` (string, required): The user’s display name.
  - `user_login` (string, required): The user’s login name.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s _after_ query parameter.

Error codes: 400, 401

## POST https://api.twitch.tv/helix/channels/vips

Adds the specified user as a VIP in the broadcaster’s channel. **Rate Limits**: The broadcaster may add a maximum of 10 VIPs within a 10-second window. __Authorization:__ Requires a user access token that includes the **channel:manage:vips** scope.

Scopes listed: channel:manage:vips

### Parameters
- `user_id` in `query` (string, required): The ID of the user to give VIP status to.
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that’s adding the user as a VIP. This ID must match the user ID in the access token.

### Response 204

Error codes: 400, 401, 404, 409, 422, 425, 429

## DELETE https://api.twitch.tv/helix/channels/vips

Removes the specified user as a VIP in the broadcaster’s channel. If the broadcaster is removing the user’s VIP status, the ID in the _broadcaster_id_ query parameter must match the user ID in the access token; otherwise, if the user is removing their VIP status themselves, the ID in the _user_id_ query parameter must match the user ID in the access token. **Rate Limits**: The broadcaster may remove a maximum of 10 VIPs within a 10-second window. __Authorization:__ Requires a user access token that includes the **channel:manage:vips** scope.

Scopes listed: channel:manage:vips

### Parameters
- `user_id` in `query` (string, required): The ID of the user to remove VIP status from.
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster who owns the channel where the user has VIP status.

### Response 204

Error codes: 400, 401, 403, 404, 422, 429
