## GET https://api.twitch.tv/helix/schedule

Gets the broadcaster’s streaming schedule. You can get the entire schedule or specific segments of the schedule. Learn More __Authorization:__ Requires an app access token or user access token.

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the streaming schedule you want to get.
- `id` in `query` (array of string): The ID of the scheduled segment to return. To specify more than one segment, include the ID of each segment you want to get. For example, `id=1234&id=5678`. You may specify a maximum of 100 IDs.
- `start_time` in `query` (string): The UTC date and time that identifies when in the broadcaster’s schedule to start returning segments. If not specified, the request returns segments starting after the current UTC date and time. Specify the date and time in RFC3339 format (for example, `2022-09-01T00:00:00Z`).
- `utc_offset` in `query` (string): Not supported.
- `first` in `query` (integer): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 25 items per page. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (object, required): The broadcaster’s streaming schedule.
  - `segments` (array of object, required): The list of broadcasts in the broadcaster’s streaming schedule.
    - `id` (string, required): An ID that identifies this broadcast segment.
    - `start_time` (string, required): The UTC date and time (in RFC3339 format) of when the broadcast starts.
    - `end_time` (string, required): The UTC date and time (in RFC3339 format) of when the broadcast ends.
    - `title` (string, required): The broadcast segment’s title.
    - `canceled_until` (string, required): Indicates whether the broadcaster canceled this segment of a recurring broadcast. If the broadcaster canceled this segment, this field is set to the same value that’s in the `end_time` field; otherwise, it’s set to **null**.
    - `category` (object, required): The type of content that the broadcaster plans to stream or **null** if not specified.
      - `id` (string, required): An ID that identifies the category that best represents the content that the broadcaster plans to stream. For example, the game’s ID if the broadcaster will play a game or the Just Chatting ID if the broadcaster will host a talk show.
      - `name` (string, required): The name of the category. For example, the game’s title if the broadcaster will play a game or Just Chatting if the broadcaster will host a talk show.
    - `is_recurring` (boolean, required): A Boolean value that determines whether the broadcast is part of a recurring series that streams at the same time each week or is a one-time broadcast. Is **true** if the broadcast is part of a recurring series.
  - `broadcaster_id` (string, required): The ID of the broadcaster that owns the broadcast schedule.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `vacation` (object, required): The dates when the broadcaster is on vacation and not streaming. Is set to **null** if vacation mode is not enabled.
    - `start_time` (string, required): The UTC date and time (in RFC3339 format) of when the broadcaster’s vacation starts.
    - `end_time` (string, required): The UTC date and time (in RFC3339 format) of when the broadcaster’s vacation ends.
  - `pagination` (object): The information used to page through a list of results. The object is empty if there are no more pages left to page through. Read more.
    - `cursor` (string): The cursor used to get the next page of results. Set the request’s _after_ query parameter to this value.

Error codes: 400, 401, 403, 404

## GET https://api.twitch.tv/helix/schedule/icalendar

Gets the broadcaster’s streaming schedule as an iCalendar. __Authorization:__ The Client-Id and Authorization headers are not required. __Response Body:__ The response body contains the iCalendar data (see RFC5545). The Content-Type response header is set to `text/calendar`.

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the streaming schedule you want to get.

### Response 200

Error codes: 400

## PATCH https://api.twitch.tv/helix/schedule/settings

Updates the broadcaster’s schedule settings, such as scheduling a vacation. __Authorization:__ Requires a user access token that includes the **channel:manage:schedule** scope.

Scopes listed: channel:manage:schedule

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose schedule settings you want to update. The ID must match the user ID in the user access token.
- `is_vacation_enabled` in `query` (boolean): A Boolean value that indicates whether the broadcaster has scheduled a vacation. Set to **true** to enable Vacation Mode and add vacation dates, or **false** to cancel a previously scheduled vacation.
- `vacation_start_time` in `query` (string): The UTC date and time of when the broadcaster’s vacation starts. Specify the date and time in RFC3339 format (for example, 2021-05-16T00:00:00Z). Required if _is_vacation_enabled_ is **true**.
- `vacation_end_time` in `query` (string): The UTC date and time of when the broadcaster’s vacation ends. Specify the date and time in RFC3339 format (for example, 2021-05-30T23:59:59Z). Required if _is_vacation_enabled_ is **true**.
- `timezone` in `query` (string): The time zone that the broadcaster broadcasts from. Specify the time zone using IANA time zone database format (for example, America/New_York). Required if _is_vacation_enabled_ is **true**.

### Response 204

Error codes: 400, 401, 404

## POST https://api.twitch.tv/helix/schedule/segment

Adds a single or recurring broadcast to the broadcaster’s streaming schedule. For information about scheduling broadcasts, see Stream Schedule. __Authorization:__ Requires a user access token that includes the **channel:manage:schedule** scope.

Scopes listed: channel:manage:schedule

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the schedule to add the broadcast segment to. This ID must match the user ID in the user access token.

### Request body
- `start_time` (string, required): The date and time that the broadcast segment starts. Specify the date and time in RFC3339 format (for example, 2021-07-01T18:00:00Z).
- `timezone` (string, required): The time zone where the broadcast takes place. Specify the time zone using IANA time zone database format (for example, America/New_York).
- `duration` (string, required): The length of time, in minutes, that the broadcast is scheduled to run. The duration must be in the range 30 through 1380 (23 hours).
- `is_recurring` (boolean): A Boolean value that determines whether the broadcast recurs weekly. Is **true** if the broadcast recurs weekly. Only partners and affiliates may add non-recurring broadcasts.
- `category_id` (string): The ID of the category that best represents the broadcast’s content. To get the category ID, use the Search Categories endpoint.
- `title` (string): The broadcast’s title. The title may contain a maximum of 140 characters.

### Response 200
- `data` (object, required): The broadcaster’s streaming scheduled.
  - `segments` (array of object, required): A list that contains the single broadcast segment that you added.
    - `id` (string, required): An ID that identifies this broadcast segment.
    - `start_time` (string, required): The UTC date and time (in RFC3339 format) of when the broadcast starts.
    - `end_time` (string, required): The UTC date and time (in RFC3339 format) of when the broadcast ends.
    - `title` (string, required): The broadcast segment’s title.
    - `canceled_until` (string, required): Indicates whether the broadcaster canceled this segment of a recurring broadcast. If the broadcaster canceled this segment, this field is set to the same value that’s in the `end_time` field; otherwise, it’s set to **null**.
    - `category` (object, required): The type of content that the broadcaster plans to stream or **null** if not specified.
      - `id` (string, required): An ID that identifies the category that best represents the content that the broadcaster plans to stream. For example, the game’s ID if the broadcaster will play a game or the Just Chatting ID if the broadcaster will host a talk show.
      - `name` (string, required): The name of the category. For example, the game’s title if the broadcaster will play a game or Just Chatting if the broadcaster will host a talk show.
    - `is_recurring` (boolean, required): A Boolean value that determines whether the broadcast is part of a recurring series that streams at the same time each week or is a one-time broadcast. Is **true** if the broadcast is part of a recurring series.
  - `broadcaster_id` (string, required): The ID of the broadcaster that owns the broadcast schedule.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `vacation` (object, required): The dates when the broadcaster is on vacation and not streaming. Is set to **null** if vacation mode is not enabled.
    - `start_time` (string, required): The UTC date and time (in RFC3339 format) of when the broadcaster’s vacation starts.
    - `end_time` (string, required): The UTC date and time (in RFC3339 format) of when the broadcaster’s vacation ends.

Error codes: 400, 401, 403

## PATCH https://api.twitch.tv/helix/schedule/segment

Updates a scheduled broadcast segment. For recurring segments, updating a segment’s title, category, duration, and timezone, changes all segments in the recurring schedule, not just the specified segment. __Authorization:__ Requires a user access token that includes the **channel:manage:schedule** scope.

Scopes listed: channel:manage:schedule

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster who owns the broadcast segment to update. This ID must match the user ID in the user access token.
- `id` in `query` (string, required): The ID of the broadcast segment to update.

### Request body
- `start_time` (string): The date and time that the broadcast segment starts. Specify the date and time in RFC3339 format (for example, 2022-08-02T06:00:00Z). **NOTE**: Only partners and affiliates may update a broadcast’s start time and only for non-recurring segments.
- `duration` (string): The length of time, in minutes, that the broadcast is scheduled to run. The duration must be in the range 30 through 1380 (23 hours).
- `category_id` (string): The ID of the category that best represents the broadcast’s content. To get the category ID, use the Search Categories endpoint.
- `title` (string): The broadcast’s title. The title may contain a maximum of 140 characters.
- `is_canceled` (boolean): A Boolean value that indicates whether the broadcast is canceled. Set to **true** to cancel the segment. **NOTE**: For recurring segments, the API cancels the first segment after the current UTC date and time and not the specified segment (unless the specified segment is the next segment after the current UTC date and time).
- `timezone` (string): The time zone where the broadcast takes place. Specify the time zone using IANA time zone database format (for example, America/New_York).

### Response 200
- `data` (object, required): The broadcaster’s streaming scheduled.
  - `segments` (array of object, required): A list that contains the single broadcast segment that you updated.
    - `id` (string, required): An ID that identifies this broadcast segment.
    - `start_time` (string, required): The UTC date and time (in RFC3339 format) of when the broadcast starts.
    - `end_time` (string, required): The UTC date and time (in RFC3339 format) of when the broadcast ends.
    - `title` (string, required): The broadcast segment’s title.
    - `canceled_until` (string, required): Indicates whether the broadcaster canceled this segment of a recurring broadcast. If the broadcaster canceled this segment, this field is set to the same value that’s in the `end_time` field; otherwise, it’s set to **null**.
    - `category` (object, required): The type of content that the broadcaster plans to stream or **null** if not specified.
      - `id` (string, required): An ID that identifies the category that best represents the content that the broadcaster plans to stream. For example, the game’s ID if the broadcaster will play a game or the Just Chatting ID if the broadcaster will host a talk show.
      - `name` (string, required): The name of the category. For example, the game’s title if the broadcaster will play a game or Just Chatting if the broadcaster will host a talk show.
    - `is_recurring` (boolean, required): A Boolean value that determines whether the broadcast is part of a recurring series that streams at the same time each week or is a one-time broadcast. Is **true** if the broadcast is part of a recurring series.
  - `broadcaster_id` (string, required): The ID of the broadcaster that owns the broadcast schedule.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `vacation` (object, required): The dates when the broadcaster is on vacation and not streaming. Is set to **null** if vacation mode is not enabled.
    - `start_time` (string, required): The UTC date and time (in RFC3339 format) of when the broadcaster’s vacation starts.
    - `end_time` (string, required): The UTC date and time (in RFC3339 format) of when the broadcaster’s vacation ends.

Error codes: 400, 401, 404

## DELETE https://api.twitch.tv/helix/schedule/segment

Removes a broadcast segment from the broadcaster’s streaming schedule. **NOTE**: For recurring segments, removing a segment removes all segments in the recurring schedule. __Authorization:__ Requires a user access token that includes the **channel:manage:schedule** scope.

Scopes listed: channel:manage:schedule

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the streaming schedule. This ID must match the user ID in the user access token.
- `id` in `query` (string, required): The ID of the broadcast segment to remove.

### Response 204

Error codes: 400, 401
