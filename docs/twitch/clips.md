## POST https://api.twitch.tv/helix/clips

Creates a clip from the broadcaster’s stream. This API captures up to 90 seconds of the broadcaster’s stream. The 90 seconds spans the point in the stream from when you called the API. For example, if you call the API at the 4:00 minute mark, the API captures from approximately the 2:35 mark to approximately the 4:05 minute mark. Twitch tries its best to capture 90 seconds of the stream, but the actual length may be less. This may occur if you begin capturing the clip near the beginning or end of the stream. By default, Twitch publishes up to the last 30 seconds of the 90 seconds window and provides a default title for the clip. To specify the title and the portion of the 90 seconds window that’s used for the clip, use the URL in the response’s `edit_url` field. You can specify a clip that’s from 5 seconds to 60 seconds in length. The URL is valid for up to 24 hours or until the clip is published, whichever comes first. Creating a clip is an asynchronous process that can take a short amount of time to complete. To determine whether the clip was successfully created, call Get Clips using the clip ID that this request returned. If Get Clips returns the clip, the clip was successfully created. If after 60 seconds Get Clips hasn’t returned the clip, assume it failed. __Authorization:__ Requires a user access token that includes the **clips:edit** scope.

Scopes listed: clips:edit

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose stream you want to create a clip from.
- `title` in `query` (string): The title of the clip.
- `duration` in `query` (number): The length of the clip in seconds. Possible values range from 5 to 60 inclusively with a precision of 0.1\. The default is 30.

### Response 202
- `data` (array of object, required): A list containing the created clip.
  - `id` (string, required): An ID that uniquely identifies the clip.
  - `edit_url` (string, required): A URL that you can use to edit the clip’s title, identify the part of the clip to publish, and publish the clip. Learn More The URL is valid for up to 24 hours or until the clip is published, whichever comes first.

Error codes: 400, 401, 403, 404

## GET https://api.twitch.tv/helix/clips

Gets one or more video clips that were captured from streams. For information about clips, see How to use clips. When using pagination for clips, note that the maximum number of results returned over multiple requests will be approximately 1,000\. If additional results are necessary, paginate over different query parameters such as multiple `started_at` and `ended_at` timeframes to refine the search. __Authorization:__ Requires an app access token or user access token. __Request Query Parameters:__ The _id_, _game_id_, and _broadcaster_id_ query parameters are mutually exclusive.

### Parameters
- `broadcaster_id` in `query` (string): An ID that identifies the broadcaster whose video clips you want to get. Use this parameter to get clips that were captured from the broadcaster’s streams.
- `game_id` in `query` (string): An ID that identifies the game whose clips you want to get. Use this parameter to get clips that were captured from streams that were playing this game.
- `id` in `query` (array of string): An ID that identifies the clip to get. To specify more than one ID, include this parameter for each clip you want to get. For example, `id=foo&id=bar`. You may specify a maximum of 100 IDs. The API ignores duplicate IDs and IDs that aren’t found.
- `started_at` in `query` (string): The start date used to filter clips. The API returns only clips within the start and end date window. Specify the date and time in RFC3339 format.
- `ended_at` in `query` (string): The end date used to filter clips. If not specified, the time window is the start date plus one week. Specify the date and time in RFC3339 format.
- `first` in `query` (integer): The maximum number of clips to return per page in the response. The minimum page size is 1 clip per page and the maximum is 100\. The default is 20.
- `before` in `query` (string): The cursor used to get the previous page of results. The **Pagination** object in the response contains the cursor’s value. Read More
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More
- `is_featured` in `query` (boolean): A Boolean value that determines whether the response includes featured clips. If **true**, returns only clips that are featured. If **false**, returns only clips that aren’t featured. All clips are returned if this parameter is not present.

### Response 200
- `data` (array of object, required): The list of video clips. For clips returned by _game_id_ or _broadcaster_id_, the list is in descending order by view count. For lists returned by _id_, the list is in the same order as the input IDs.
  - `id` (string, required): An ID that uniquely identifies the clip.
  - `url` (string, required): A URL to the clip.
  - `embed_url` (string, required): A URL that you can use in an iframe to embed the clip (see Embedding Video and Clips).
  - `broadcaster_id` (string, required): An ID that identifies the broadcaster that the video was clipped from.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `creator_id` (string, required): An ID that identifies the user that created the clip.
  - `creator_name` (string, required): The user’s display name.
  - `video_id` (string, required): An ID that identifies the video that the clip came from. This field contains an empty string if the video is not available.
  - `game_id` (string, required): The ID of the game that was being played when the clip was created.
  - `language` (string, required): The ISO 639-1 two-letter language code that the broadcaster broadcasts in. For example, _en_ for English. The value is _other_ if the broadcaster uses a language that Twitch doesn’t support.
  - `title` (string, required): The title of the clip.
  - `view_count` (integer, required): The number of times the clip has been viewed.
  - `created_at` (string, required): The date and time of when the clip was created. The date and time is in RFC3339 format.
  - `thumbnail_url` (string, required): A URL to a thumbnail image of the clip.
  - `duration` (number, required): The length of the clip, in seconds. Precision is 0.1.
  - `vod_offset` (integer, required): The zero-based offset, in seconds, to where the clip starts in the video (VOD). Is **null** if the video is not available or hasn’t been created yet from the live stream (see `video_id`). Note that there’s a delay between when a clip is created during a broadcast and when the offset is set. During the delay period, `vod_offset` is **null**. The delay is indeterminant but is typically minutes long.
  - `is_featured` (boolean, required): A Boolean value that indicates if the clip is featured or not.
- `pagination` (object): The information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Set the request’s _after_ or _before_ query parameter to this value depending on whether you’re paging forwards or backwards.

Error codes: 400, 401, 404

## GET https://api.twitch.tv/helix/clips/downloads

NEW Provides URLs to download the video file(s) for the specified clips. For information about clips, see How to use clips. These links are temporary and should have a long-term expectation to expire. **Rate Limits**: Limited to 100 requests per minute. __Authorization:__ Requires an app access token or user access token that includes the `editor:manage:clips` or `channel:manage:clips` scope.

Scopes listed: channel:manage:clips, editor:manage:clips

### Parameters
- `editor_id` in `query` (string, required): The User ID of the editor for the channel you want to download a clip for. If using the broadcaster’s auth token, this is the same as `broadcaster_id`. This must match the `user_id` in the user access token.
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster you want to download clips for.
- `clip_id` in `query` (array of string, required): The ID that identifies the clip you want to download. Include this parameter for each clip you want to download, up to a maximum of 10 clips. For example, `clip_id=SleepyGiftedPeppermintNerfRedBlaster-KbkBXYt3lOk3jy8-&clip_id=WimpyAltruisticKleeKeyboardCat-EiY5yMrEwZ4i4gwC`.

### Response 200
- `data` (array of object, required): List of clips and their download URLs.
  - `clip_id` (string, required): An ID that uniquely identifies the clip.
  - `landscape_download_url` (string, required): The landscape URL to download the clip. This field is `null` if the URL is not available.
  - `portrait_download_url` (string, required): The portrait URL to download the clip. This field is `null` if the URL is not available.

Error codes: 400, 401, 403, 500
