## GET https://api.twitch.tv/helix/polls

Gets a list of polls that the broadcaster created. Polls are available for 90 days after they’re created. __Authorization:__ Requires a user access token that includes the **channel:read:polls** or **channel:manage:polls** scope.

Scopes listed: channel:manage:polls, channel:read:polls

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that created the polls. This ID must match the user ID in the user access token.
- `id` in `query` (array of string): A list of IDs that identify the polls to return. To specify more than one ID, include this parameter for each poll you want to get. For example, `id=1234&id=5678`. You may specify a maximum of 20 IDs. Specify this parameter only if you want to filter the list that the request returns. The endpoint ignores duplicate IDs and those not owned by this broadcaster.
- `first` in `query` (string): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 20 items per page. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): A list of polls. The polls are returned in descending order of start time unless you specify IDs in the request, in which case they're returned in the same order as you passed them in the request. The list is empty if the broadcaster hasn't created polls.
  - `id` (string, required): An ID that identifies the poll.
  - `broadcaster_id` (string, required): An ID that identifies the broadcaster that created the poll.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `title` (string, required): The question that viewers are voting on. For example, _What game should I play next?_ The title may contain a maximum of 60 characters.
  - `choices` (array of object, required): A list of choices that viewers can choose from. The list will contain a minimum of two choices and up to a maximum of five choices.
    - `id` (string, required): An ID that identifies this choice.
    - `title` (string, required): The choice’s title. The title may contain a maximum of 25 characters.
    - `votes` (integer, required): The total number of votes cast for this choice.
    - `channel_points_votes` (integer, required): The number of votes cast using Channel Points.
    - `bits_votes` (integer, required): Not used; will be set to 0.
  - `bits_voting_enabled` (boolean, required): Not used; will be set to **false**.
  - `bits_per_vote` (integer, required): Not used; will be set to 0.
  - `channel_points_voting_enabled` (boolean, required): A Boolean value that indicates whether viewers may cast additional votes using Channel Points. For information about Channel Points, see Channel Points Guide.
  - `channel_points_per_vote` (integer, required): The number of points the viewer must spend to cast one additional vote.
  - `status` (string, required): The poll’s status. Valid values are: * ACTIVE — The poll is running. * COMPLETED — The poll ended on schedule (see the `duration` field). * TERMINATED — The poll was terminated before its scheduled end. * ARCHIVED — The poll has been archived and is no longer visible on the channel. * MODERATED — The poll was deleted. * INVALID — Something went wrong while determining the state. Values: "ACTIVE", "COMPLETED", "TERMINATED", "ARCHIVED", "MODERATED", "INVALID"
  - `duration` (integer, required): The length of time (in seconds) that the poll will run for.
  - `started_at` (string, required): The UTC date and time (in RFC3339 format) of when the poll began.
  - `ended_at` (string, required): The UTC date and time (in RFC3339 format) of when the poll ended. If `status` is ACTIVE, this field is set to **null**.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request's _after_ query parameter.

Error codes: 400, 401, 404

## POST https://api.twitch.tv/helix/polls

Creates a poll that viewers in the broadcaster’s channel can vote on. The poll begins as soon as it’s created. You may run only one poll at a time. __Authorization:__ Requires a user access token that includes the **channel:manage:polls** scope.

Scopes listed: channel:manage:polls

### Request body
- `broadcaster_id` (string, required): The ID of the broadcaster that’s running the poll. This ID must match the user ID in the user access token.
- `title` (string, required): The question that viewers will vote on. For example, _What game should I play next?_ The question may contain a maximum of 60 characters.
- `choices` (array of object, required): A list of choices that viewers may choose from. The list must contain a minimum of 2 choices and up to a maximum of 5 choices.
  - `title` (string, required): One of the choices the viewer may select. The choice may contain a maximum of 25 characters.
- `duration` (integer, required): The length of time (in seconds) that the poll will run for. The minimum is 15 seconds and the maximum is 1800 seconds (30 minutes).
- `channel_points_voting_enabled` (boolean): A Boolean value that indicates whether viewers may cast additional votes using Channel Points. If **true**, the viewer may cast more than one vote but each additional vote costs the number of Channel Points specified in `channel_points_per_vote`. The default is **false** (viewers may cast only one vote). For information about Channel Points, see Channel Points Guide.
- `channel_points_per_vote` (integer): The number of points that the viewer must spend to cast one additional vote. The minimum is 1 and the maximum is 1000000\. Set only if `ChannelPointsVotingEnabled` is **true**.

### Response 200
- `data` (array of object, required): A list that contains the single poll that you created.
  - `id` (string, required): An ID that identifies the poll.
  - `broadcaster_id` (string, required): An ID that identifies the broadcaster that created the poll.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `title` (string, required): The question that viewers are voting on. For example, _What game should I play next?_ The title may contain a maximum of 60 characters.
  - `choices` (array of object, required): A list of choices that viewers can choose from. The list will contain a minimum of two choices and up to a maximum of five choices.
    - `id` (string, required): An ID that identifies this choice.
    - `title` (string, required): The choice’s title. The title may contain a maximum of 25 characters.
    - `votes` (integer, required): The total number of votes cast for this choice.
    - `channel_points_votes` (integer, required): The number of votes cast using Channel Points.
    - `bits_votes` (integer, required): Not used; will be set to 0.
  - `bits_voting_enabled` (boolean, required): Not used; will be set to **false**.
  - `bits_per_vote` (integer, required): Not used; will be set to 0.
  - `channel_points_voting_enabled` (boolean, required): A Boolean value that indicates whether viewers may cast additional votes using Channel Points. For information about Channel Points, see Channel Points Guide.
  - `channel_points_per_vote` (integer, required): The number of points the viewer must spend to cast one additional vote.
  - `status` (string, required): The poll’s status. Valid values are: * ACTIVE — The poll is running. * COMPLETED — The poll ended on schedule (see the `duration` field). * TERMINATED — The poll was terminated before its scheduled end. * ARCHIVED — The poll has been archived and is no longer visible on the channel. * MODERATED — The poll was deleted. * INVALID — Something went wrong while determining the state. Values: "ACTIVE", "COMPLETED", "TERMINATED", "ARCHIVED", "MODERATED", "INVALID"
  - `duration` (integer, required): The length of time (in seconds) that the poll will run for.
  - `started_at` (string, required): The UTC date and time (in RFC3339 format) of when the poll began.
  - `ended_at` (string, required): The UTC date and time (in RFC3339 format) of when the poll ended. If `status` is ACTIVE, this field is set to **null**.

Error codes: 400, 401

## PATCH https://api.twitch.tv/helix/polls

Ends an active poll. You have the option to end it or end it and archive it. __Authorization:__ Requires a user access token that includes the **channel:manage:polls** scope.

Scopes listed: channel:manage:polls

### Request body
- `broadcaster_id` (string, required): The ID of the broadcaster that’s running the poll. This ID must match the user ID in the user access token.
- `id` (string, required): The ID of the poll to update.
- `status` (string, required): The status to set the poll to. Possible case-sensitive values are: * TERMINATED — Ends the poll before the poll is scheduled to end. The poll remains publicly visible. * ARCHIVED — Ends the poll before the poll is scheduled to end, and then archives it so it's no longer publicly visible. Values: "TERMINATED", "ARCHIVED"

### Response 200
- `data` (array of object, required): A list that contains the poll that you ended.
  - `id` (string, required): An ID that identifies the poll.
  - `broadcaster_id` (string, required): An ID that identifies the broadcaster that created the poll.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `title` (string, required): The question that viewers are voting on. For example, _What game should I play next?_ The title may contain a maximum of 60 characters.
  - `choices` (array of object, required): A list of choices that viewers can choose from. The list will contain a minimum of two choices and up to a maximum of five choices.
    - `id` (string, required): An ID that identifies this choice.
    - `title` (string, required): The choice’s title. The title may contain a maximum of 25 characters.
    - `votes` (integer, required): The total number of votes cast for this choice.
    - `channel_points_votes` (integer, required): The number of votes cast using Channel Points.
    - `bits_votes` (integer, required): Not used; will be set to 0.
  - `bits_voting_enabled` (boolean, required): Not used; will be set to **false**.
  - `bits_per_vote` (integer, required): Not used; will be set to 0.
  - `channel_points_voting_enabled` (boolean, required): A Boolean value that indicates whether viewers may cast additional votes using Channel Points. For information about Channel Points, see Channel Points Guide.
  - `channel_points_per_vote` (integer, required): The number of points the viewer must spend to cast one additional vote.
  - `status` (string, required): The poll’s status. Valid values are: * ACTIVE — The poll is running. * COMPLETED — The poll ended on schedule (see the `duration` field). * TERMINATED — The poll was terminated before its scheduled end. * ARCHIVED — The poll has been archived and is no longer visible on the channel. * MODERATED — The poll was deleted. * INVALID — Something went wrong while determining the state. Values: "ACTIVE", "COMPLETED", "TERMINATED", "ARCHIVED", "MODERATED", "INVALID"
  - `duration` (integer, required): The length of time (in seconds) that the poll will run for.
  - `started_at` (string, required): The UTC date and time (in RFC3339 format) of when the poll began.
  - `ended_at` (string, required): The UTC date and time (in RFC3339 format) of when the poll ended. If `status` is ACTIVE, this field is set to **null**.

Error codes: 400, 401
