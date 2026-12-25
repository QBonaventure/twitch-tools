## GET https://api.twitch.tv/helix/games/top

Gets information about all broadcasts on Twitch. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `first` in `query` (integer): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100 items per page. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More
- `before` in `query` (string): The cursor used to get the previous page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): The list of broadcasts. The broadcasts are sorted by the number of viewers, with the most popular first.
  - `id` (string, required): An ID that identifies the category or game.
  - `name` (string, required): The category’s or game’s name.
  - `box_art_url` (string, required): A URL to the category’s or game’s box art. You must replace the `{width}x{height}` placeholder with the size of image you want.
  - `igdb_id` (string, required): The ID that IGDB uses to identify this game. If the IGDB ID is not available to Twitch, this field is set to an empty string.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s _after_ or _before_ query parameter to get the next or previous page of results.

Error codes: 400, 401

## GET https://api.twitch.tv/helix/games

Gets information about specified categories or games. You may get up to 100 categories or games by specifying their ID or name. You may specify all IDs, all names, or a combination of IDs and names. If you specify a combination of IDs and names, the total number of IDs and names must not exceed 100. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `id` in `query` (array of string): The ID of the category or game to get. Include this parameter for each category or game you want to get. For example, `&id=1234&id=5678`. You may specify a maximum of 100 IDs. The endpoint ignores duplicate and invalid IDs or IDs that weren’t found.
- `name` in `query` (array of string): The name of the category or game to get. The name must exactly match the category’s or game’s title. Include this parameter for each category or game you want to get. For example, `&name=foo&name=bar`. You may specify a maximum of 100 names. The endpoint ignores duplicate names and names that weren’t found.
- `igdb_id` in `query` (array of string): The IGDB ID of the game to get. Include this parameter for each game you want to get. For example, `&igdb_id=1234&igdb_id=5678`. You may specify a maximum of 100 IDs. The endpoint ignores duplicate and invalid IDs or IDs that weren’t found.

### Response 200
- `data` (array of object, required): The list of categories and games. The list is empty if the specified categories and games weren’t found.
  - `id` (string, required): An ID that identifies the category or game.
  - `name` (string, required): The category’s or game’s name.
  - `box_art_url` (string, required): A URL to the category’s or game’s box art. You must replace the `{width}x{height}` placeholder with the size of image you want.
  - `igdb_id` (string, required): The ID that IGDB uses to identify this game. If the IGDB ID is not available to Twitch, this field is set to an empty string.

Error codes: 400, 401
