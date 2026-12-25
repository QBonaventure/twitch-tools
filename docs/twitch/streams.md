## GET https://api.twitch.tv/helix/streams/key

Gets the channel’s stream key. __Authorization:__ Requires a user access token that includes the **channel:read:stream_key** scope.

Scopes listed: channel:read:stream_key

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the channel. The ID must match the user ID in the access token.

### Response 200
- `data` (array of object, required): A list that contains the channel’s stream key.
  - `stream_key` (string, required): The channel’s stream key.

Error codes: 400, 401, 403

## GET https://api.twitch.tv/helix/streams

Gets a list of all streams. The list is in descending order by the number of viewers watching the stream. Because viewers come and go during a stream, it’s possible to find duplicate or missing streams in the list as you page through the results. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `user_id` in `query` (array of string): A user ID used to filter the list of streams. Returns only the streams of those users that are broadcasting. You may specify a maximum of 100 IDs. To specify multiple IDs, include the _user_id_ parameter for each user. For example, `&user_id=1234&user_id=5678`.
- `user_login` in `query` (array of string): A user login name used to filter the list of streams. Returns only the streams of those users that are broadcasting. You may specify a maximum of 100 login names. To specify multiple names, include the _user_login_ parameter for each user. For example, `&user_login=foo&user_login=bar`.
- `game_id` in `query` (array of string): A game (category) ID used to filter the list of streams. Returns only the streams that are broadcasting the game (category). You may specify a maximum of 100 IDs. To specify multiple IDs, include the _game_id_ parameter for each game. For example, `&game_id=9876&game_id=5432`.
- `type` in `query` (string): The type of stream to filter the list of streams by. Possible values are: * all * live The default is _all_. Values: "all", "live"
- `language` in `query` (array of string): A language code used to filter the list of streams. Returns only streams that broadcast in the specified language. Specify the language using an ISO 639-1 two-letter language code or _other_ if the broadcast uses a language not in the list of supported stream languages. You may specify a maximum of 100 language codes. To specify multiple languages, include the _language_ parameter for each language. For example, `&language=de&language=fr`.
- `first` in `query` (integer): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100 items per page. The default is 20.
- `before` in `query` (string): The cursor used to get the previous page of results. The **Pagination** object in the response contains the cursor’s value. Read More
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): The list of streams.
  - `id` (string, required): An ID that identifies the stream. You can use this ID later to look up the video on demand (VOD).
  - `user_id` (string, required): The ID of the user that’s broadcasting the stream.
  - `user_login` (string, required): The user’s login name.
  - `user_name` (string, required): The user’s display name.
  - `game_id` (string, required): The ID of the category or game being played.
  - `game_name` (string, required): The ID of the category or game being played.
  - `type` (string, required): The type of stream. Possible values are: * live If an error occurs, this field is set to an empty string. Values: "live"
  - `title` (string, required): The stream’s title. Is an empty string if not set.
  - `viewer_count` (integer, required): The number of users watching the stream.
  - `started_at` (string, required): The UTC date and time (in RFC3339 format) of when the broadcast began.
  - `language` (string, required): The language that the stream uses. This is an ISO 639-1 two-letter language code or _other_ if the stream uses a language not in the list of supported stream languages.
  - `thumbnail_url` (string, required): A URL to an image of a frame from the last 5 minutes of the stream. Replace the width and height placeholders in the URL (`{width}x{height}`) with the size of the image you want, in pixels.
  - `tag_ids` (array of string, required): **IMPORTANT** As of February 28, 2023, this field is deprecated and returns only an empty array. If you use this field, please update your code to use the `tags` field. The list of tags that apply to the stream. The list contains IDs only when the channel is steaming live. For a list of possible tags, see List of All Tags. The list doesn’t include Category Tags.
  - `tags` (array of string, required): The tags applied to the stream.
  - `is_mature` (boolean, required): **IMPORTANT** This field is deprecated and returns only `false`. A Boolean value that indicates whether the stream is meant for mature audiences.
- `pagination` (object): The information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Set the request’s _after_ or _before_ query parameter to this value depending on whether you’re paging forwards or backwards.

Error codes: 400, 401

## GET https://api.twitch.tv/helix/streams/followed

Gets the list of broadcasters that the user follows and that are streaming live. __Authorization:__ Requires a user access token that includes the **user:read:follows** scope.

Scopes listed: user:read:follows

### Parameters
- `user_id` in `query` (string, required): The ID of the user whose list of followed streams you want to get. This ID must match the user ID in the access token.
- `first` in `query` (integer): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100 items per page. The default is 100.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): The list of live streams of broadcasters that the specified user follows. The list is in descending order by the number of viewers watching the stream. Because viewers come and go during a stream, it’s possible to find duplicate or missing streams in the list as you page through the results. The list is empty if none of the followed broadcasters are streaming live.
  - `id` (string, required): An ID that identifies the stream. You can use this ID later to look up the video on demand (VOD).
  - `user_id` (string, required): The ID of the user that’s broadcasting the stream.
  - `user_login` (string, required): The user’s login name.
  - `user_name` (string, required): The user’s display name.
  - `game_id` (string, required): The ID of the category or game being played.
  - `game_name` (string, required): The ID of the category or game being played.
  - `type` (string, required): The type of stream. Possible values are: * live If an error occurs, this field is set to an empty string. Values: "live"
  - `title` (string, required): The stream’s title. Is an empty string if not set.
  - `viewer_count` (integer, required): The number of users watching the stream.
  - `started_at` (string, required): The UTC date and time (in RFC3339 format) of when the broadcast began.
  - `language` (string, required): The language that the stream uses. This is an ISO 639-1 two-letter language code or _other_ if the stream uses a language not in the list of supported stream languages.
  - `thumbnail_url` (string, required): A URL to an image of a frame from the last 5 minutes of the stream. Replace the width and height placeholders in the URL (`{width}x{height}`) with the size of the image you want, in pixels.
  - `tag_ids` (array of string, required): **IMPORTANT** As of February 28, 2023, this field is deprecated and returns only an empty array. If you use this field, please update your code to use the `tags` field. The list of tags that apply to the stream. The list contains IDs only when the channel is steaming live. For a list of possible tags, see List of All Tags. The list doesn’t include Category Tags.
  - `tags` (array of string, required): The tags applied to the stream.
  - `is_mature` (boolean, required): **IMPORTANT** This field is deprecated and returns only `false`. A Boolean value that indicates whether the stream is meant for mature audiences.
- `pagination` (object): The information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Set the request’s _after_ query parameter to this value.

Error codes: 400, 401

## POST https://api.twitch.tv/helix/streams/markers

Adds a marker to a live stream. A marker is an arbitrary point in a live stream that the broadcaster or editor wants to mark, so they can return to that spot later to create video highlights. For more information on these features, see Creating Highlights and Stream Markers. You may not add markers: * If the stream is not live. * If the stream has not enabled video on demand (VOD). * If the stream is a rerun of a past broadcast. __Authorization:__ Requires a user access token that includes the **channel:manage:broadcast** scope.

Scopes listed: channel:manage:broadcast

### Request body
- `user_id` (string, required): The ID of the broadcaster that’s streaming content. This ID must match the user ID in the access token or the user in the access token must be one of the broadcaster’s editors.
- `description` (string): A short description of the marker to help the user remember why they marked the location. The maximum length of the description is 140 characters.

### Response 200
- `data` (array of object, required): A list that contains the single marker that you added.
  - `id` (string, required): An ID that identifies this marker.
  - `created_at` (string, required): The UTC date and time (in RFC3339 format) of when the user created the marker.
  - `position_seconds` (integer, required): The relative offset (in seconds) of the marker from the beginning of the stream.
  - `description` (string, required): A description that the user gave the marker to help them remember why they marked the location.

Error codes: 400, 401, 403, 404

## GET https://api.twitch.tv/helix/streams/markers

Gets a list of markers from the user’s most recent stream or from the specified VOD/video. A marker is an arbitrary point in a live stream that the broadcaster or editor marked, so they can return to that spot later to create video highlights. For more information on these features, see Creating Highlights and Stream Markers. __Authorization:__ Requires a user access token that includes the **user:read:broadcast** or **channel:manage:broadcast** scope.

Scopes listed: channel:manage:broadcast, user:read:broadcast

### Parameters
- `user_id` in `query` (string): A user ID. The request returns the markers from this user’s most recent video. This ID must match the user ID in the access token or the user in the access token must be one of the broadcaster’s editors. This parameter and the _video_id_ query parameter are mutually exclusive.
- `video_id` in `query` (string): A video on demand (VOD)/video ID. The request returns the markers from this VOD/video. The user in the access token must own the video or the user must be one of the broadcaster’s editors. This parameter and the _user_id_ query parameter are mutually exclusive.
- `first` in `query` (string): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100 items per page. The default is 20.
- `before` in `query` (string): The cursor used to get the previous page of results. The **Pagination** object in the response contains the cursor’s value. Read More
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): The list of markers grouped by the user that created the marks.
  - `user_id` (string, required): The ID of the user that created the marker.
  - `user_name` (string, required): The user’s display name.
  - `user_login` (string, required): The user’s login name.
  - `videos` (array of object, required): A list of videos that contain markers. The list contains a single video.
    - `video_id` (string, required): An ID that identifies this video.
    - `markers` (array of object, required): The list of markers in this video. The list in ascending order by when the marker was created.
      - `id` (string, required): An ID that identifies this marker.
      - `created_at` (string, required): The UTC date and time (in RFC3339 format) of when the user created the marker.
      - `description` (string, required): The description that the user gave the marker to help them remember why they marked the location. Is an empty string if the user didn’t provide one.
      - `position_seconds` (integer, required): The relative offset (in seconds) of the marker from the beginning of the stream.
      - `url` (string, required): A URL that opens the video in Twitch Highlighter.
- `pagination` (object): The information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Set the request’s _after_ or _before_ query parameter to this value depending on whether you’re paging forwards or backwards.

Error codes: 400, 401, 403, 404

## GET https://api.twitch.tv/helix/streams/tags

**IMPORTANT** Twitch is moving from Twitch-defined tags to channel-defined tags. **IMPORTANT** As of February 28, 2023, this endpoint returns an empty array. On July 13, 2023, it will return a 410 response. If you use this endpoint, please update your code to use Get Channel Information. Gets the list of stream tags that the broadcaster or Twitch added to their channel. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose stream tags you want to get.

### Response 200
- `data` (array of object, required): The list of stream tags. The list is empty if the broadcaster or Twitch hasn’t added tags to the broadcaster’s channel.
  - `tag_id` (string, required): An ID that identifies this tag.
  - `is_auto` (boolean, required): A Boolean value that determines whether the tag is an automatic tag. An automatic tag is one that Twitch adds to the stream. Broadcasters may not add automatic tags to their channel. The value is **true** if the tag is an automatic tag; otherwise, **false**.
  - `localization_names` (object, required): A dictionary that contains the localized names of the tag. The key is in the form, <locale>-<coutry/region>. For example, en-us. The value is the localized name.
    - `<key>` (string): 
  - `localization_descriptions` (object, required): A dictionary that contains the localized descriptions of the tag. The key is in the form, <locale>-<coutry/region>. For example, en-us. The value is the localized description.
    - `<key>` (string): 

Error codes: 400, 401
