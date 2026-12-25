## GET https://api.twitch.tv/helix/search/categories

Gets the games or categories that match the specified query. To match, the category’s name must contain all parts of the query string. For example, if the query string is 42, the response includes any category name that contains 42 in the title. If the query string is a phrase like _love computer_, the response includes any category name that contains the words love and computer anywhere in the name. The comparison is case insensitive. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `query` in `query` (string, required): The URI-encoded search string. For example, encode _#archery_ as `%23archery` and search strings like _angel of death_ as `angel%20of%20death`.
- `first` in `query` (integer): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100 items per page. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): The list of games or categories that match the query. The list is empty if there are no matches.
  - `box_art_url` (string, required): A URL to an image of the game’s box art or streaming category.
  - `name` (string, required): The name of the game or category.
  - `id` (string, required): An ID that uniquely identifies the game or category.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through.Read More
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s _after_ query parameter.

Error codes: 400, 401

## GET https://api.twitch.tv/helix/search/channels

Gets the channels that match the specified query and have streamed content within the past 6 months. The fields that the API uses for comparison depends on the value that the _live_only_ query parameter is set to. If _live_only_ is **false**, the API matches on the broadcaster’s login name. However, if _live_only_ is **true**, the API matches on the broadcaster’s name and category name. To match, the beginning of the broadcaster’s name or category must match the query string. The comparison is case insensitive. If the query string is angel_of_death, it matches all names that begin with angel_of_death. However, if the query string is a phrase like _angel of death_, it matches to names starting with angelofdeath or names starting with angel_of_death. By default, the results include both live and offline channels. To get only live channels set the _live_only_ query parameter to **true**. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `query` in `query` (string, required): The URI-encoded search string. For example, encode search strings like _angel of death_ as `angel%20of%20death`.
- `live_only` in `query` (boolean): A Boolean value that determines whether the response includes only channels that are currently streaming live. Set to **true** to get only channels that are streaming live; otherwise, **false** to get live and offline channels. The default is **false**.
- `first` in `query` (integer): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100 items per page. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): The list of channels that match the query. The list is empty if there are no matches.
  - `broadcaster_language` (string, required): The ISO 639-1 two-letter language code of the language used by the broadcaster. For example, _en_ for English. If the broadcaster uses a language not in the list of supported stream languages, the value is _other_.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `display_name` (string, required): The broadcaster’s display name.
  - `game_id` (string, required): The ID of the game that the broadcaster is playing or last played.
  - `game_name` (string, required): The name of the game that the broadcaster is playing or last played.
  - `id` (string, required): An ID that uniquely identifies the channel (this is the broadcaster’s ID).
  - `is_live` (boolean, required): A Boolean value that determines whether the broadcaster is streaming live. Is **true** if the broadcaster is streaming live; otherwise, **false**.
  - `tag_ids` (array of string, required): **IMPORTANT** As of February 28, 2023, this field is deprecated and returns only an empty array. If you use this field, please update your code to use the `tags` field. The list of tags that apply to the stream. The list contains IDs only when the channel is steaming live. For a list of possible tags, see List of All Tags. The list doesn’t include Category Tags.
  - `tags` (array of string, required): The tags applied to the channel.
  - `thumbnail_url` (string, required): A URL to a thumbnail of the broadcaster’s profile image.
  - `title` (string, required): The stream’s title. Is an empty string if the broadcaster didn’t set it.
  - `started_at` (string, required): The UTC date and time (in RFC3339 format) of when the broadcaster started streaming. The string is empty if the broadcaster is not streaming live.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through.Read More
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s _after_ query parameter.

Error codes: 400, 401
