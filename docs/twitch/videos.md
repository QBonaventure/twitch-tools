## POST https://api.twitch.tv/helix/videos/clips

NEW Creates a clip from a broadcaster’s VOD on behalf of the broadcaster or an editor of the channel. Since a live stream is actively creating a VOD, this endpoint can also be used to create a clip from earlier in the current stream. The duration of a clip can be from 5 seconds to 60 seconds in length, with a default of 30 seconds if not specified. `vod_offset` indicates where the clip will end. In other words, the clip will start at (`vod_offset` \- `duration`) and end at `vod_offset`. This means that the value of `vod_offset` must greater than or equal to the value of `duration`. The URL in the response’s `edit_url` field allows you to edit the clip’s title, feature the clip, create a portrait version of the clip, download the clip media, and share the clip directly to social platforms. __Authorization:__ Requires an app access token or user access token that includes the **editor:manage:clips** or **channel:manage:clips** scope.

Scopes listed: channel:manage:clips, editor:manage:clips

### Parameters
- `editor_id` in `query` (string, required): The user ID of the editor for the channel you want to create a clip for. If using the broadcaster’s auth token, this is the same as broadcaster_id. This must match the user_id in the user access token.
- `broadcaster_id` in `query` (string, required): The user ID for the channel you want to create a clip for.
- `vod_id` in `query` (string, required): ID of the VOD the user wants to clip.
- `vod_offset` in `query` (integer, required): The zero-based offset, in seconds, to where the clip should end in the video (VOD). See this endpoint’s description for more information on how to use this parameter.
- `duration` in `query` (number): The length of the clip, in seconds. Precision is 0.1\. Defaults to 30\. Min: 5 seconds, Max: 60 seconds.
- `title` in `query` (string, required): The title of the clip.

### Response 202
- `data` (array of object, required): A list containing the created clip.
  - `id` (string, required): An ID that uniquely identifies the clip.
  - `edit_url` (string, required): A URL you can use to edit the clip’s title, feature the clip, create a portrait version of the clip, download the clip media, and share the clip directly to third-party platforms.

Error codes: 400, 401, 403, 404

## GET https://api.twitch.tv/helix/videos

Gets information about one or more published videos. You may get videos by ID, by user, or by game/category. You may apply several filters to get a subset of the videos. The filters are applied as an AND operation to each video. For example, if _language_ is set to ‘de’ and _game_id_ is set to 21779, the response includes only videos that show playing League of Legends by users that stream in German. The filters apply only if you get videos by user ID or game ID. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `id` in `query` (array of string): A list of IDs that identify the videos you want to get. To get more than one video, include this parameter for each video you want to get. For example, `id=1234&id=5678`. You may specify a maximum of 100 IDs. The endpoint ignores duplicate IDs and IDs that weren't found (if there's at least one valid ID). The _id_, _user_id_, and _game_id_ parameters are mutually exclusive.
- `user_id` in `query` (string): The ID of the user whose list of videos you want to get. The _id_, _user_id_, and _game_id_ parameters are mutually exclusive.
- `game_id` in `query` (string): A category or game ID. The response contains a maximum of 500 videos that show this content. To get category/game IDs, use the Search Categories endpoint. The _id_, _user_id_, and _game_id_ parameters are mutually exclusive.
- `language` in `query` (string): A filter used to filter the list of videos by the language that the video owner broadcasts in. For example, to get videos that were broadcast in German, set this parameter to the ISO 639-1 two-letter code for German (i.e., DE). For a list of supported languages, see Supported Stream Language. If the language is not supported, use “other.” Specify this parameter only if you specify the _game_id_ query parameter.
- `period` in `query` (string): A filter used to filter the list of videos by when they were published. For example, videos published in the last week. Possible values are: * all * day * month * week The default is "all," which returns videos published in all periods. Specify this parameter only if you specify the _game_id_ or _user_id_ query parameter. Values: "all", "day", "month", "week"
- `sort` in `query` (string): The order to sort the returned videos in. Possible values are: * time — Sort the results in descending order by when they were created (i.e., latest video first). * trending — Sort the results in descending order by biggest gains in viewership (i.e., highest trending video first). * views — Sort the results in descending order by most views (i.e., highest number of views first). The default is "time." Specify this parameter only if you specify the _game_id_ or _user_id_ query parameter. Values: "time", "trending", "views"
- `type` in `query` (string): A filter used to filter the list of videos by the video's type. Possible case-sensitive values are: * all * archive — On-demand videos (VODs) of past streams. * highlight — Highlight reels of past streams. * upload — External videos that the broadcaster uploaded using the Video Producer. The default is "all," which returns all video types. Specify this parameter only if you specify the _game_id_ or _user_id_ query parameter. Values: "all", "archive", "highlight", "upload"
- `first` in `query` (string): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100\. The default is 20. Specify this parameter only if you specify the _game_id_ or _user_id_ query parameter.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More Specify this parameter only if you specify the _user_id_ query parameter.
- `before` in `query` (string): The cursor used to get the previous page of results. The **Pagination** object in the response contains the cursor’s value. Read More Specify this parameter only if you specify the _user_id_ query parameter.

### Response 200
- `data` (array of object, required): The list of published videos that match the filter criteria.
  - `id` (string, required): An ID that identifies the video.
  - `stream_id` (string, required): The ID of the stream that the video originated from if the video's type is "archive;" otherwise, **null**.
  - `user_id` (string, required): The ID of the broadcaster that owns the video.
  - `user_login` (string, required): The broadcaster's login name.
  - `user_name` (string, required): The broadcaster's display name.
  - `title` (string, required): The video's title.
  - `description` (string, required): The video's description.
  - `created_at` (string, required): The date and time, in UTC, of when the video was created. The timestamp is in RFC3339 format.
  - `published_at` (string, required): The date and time, in UTC, of when the video was published. The timestamp is in RFC3339 format.
  - `url` (string, required): The video's URL.
  - `thumbnail_url` (string, required): A URL to a thumbnail image of the video. Before using the URL, you must replace the `%{width}` and `%{height}` placeholders with the width and height of the thumbnail you want returned. Due to current limitations, `${width}` must be 320 and `${height}` must be 180.
  - `viewable` (string, required): The video's viewable state. Always set to **public**.
  - `view_count` (integer, required): The number of times that users have watched the video.
  - `language` (string, required): The ISO 639-1 two-letter language code that the video was broadcast in. For example, the language code is DE if the video was broadcast in German. For a list of supported languages, see Supported Stream Language. The language value is "other" if the video was broadcast in a language not in the list of supported languages.
  - `type` (string, required): The video's type. Possible values are: * archive — An on-demand video (VOD) of one of the broadcaster's past streams. * highlight — A highlight reel of one of the broadcaster's past streams. See Creating Highlights. * upload — A video that the broadcaster uploaded to their video library. See Upload under Video Producer. Values: "archive", "highlight", "upload"
  - `duration` (string, required): The video's length in ISO 8601 duration format. For example, 3m21s represents 3 minutes, 21 seconds.
  - `muted_segments` (array of object, required): The segments that Twitch Audio Recognition muted; otherwise, **null**.
    - `duration` (integer, required): The duration of the muted segment, in seconds.
    - `offset` (integer, required): The offset, in seconds, from the beginning of the video to where the muted segment begins.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request's _after_ or _before_ query parameter depending on whether you're paging forwards or backwards through the results.

Error codes: 400, 401, 404

## DELETE https://api.twitch.tv/helix/videos

Deletes one or more videos. You may delete past broadcasts, highlights, or uploads. __Authorization:__ Requires a user access token that includes the **channel:manage:videos** scope.

Scopes listed: channel:manage:videos

### Parameters
- `id` in `query` (array of string, required): The list of videos to delete. To specify more than one video, include the _id_ parameter for each video to delete. For example, `id=1234&id=5678`. You can delete a maximum of 5 videos per request. Ignores invalid video IDs. If the user doesn’t have permission to delete one of the videos in the list, none of the videos are deleted.

### Response 200
- `data` (array of string, required): The list of IDs of the videos that were deleted.

Error codes: 400, 401
