## GET https://api.twitch.tv/helix/tags/streams

**IMPORTANT** Twitch is moving from Twitch-defined tags to channel-defined tags. **IMPORTANT** As of February 28, 2023, this endpoint returns an empty array. On July 13, 2023, it will return a 410 response. Gets a list of all stream tags that Twitch defines. The broadcaster may apply any of these to their channel except automatic tags. For an online list of the possible tags, see List of All Tags. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `tag_id` in `query` (array of string): The ID of the tag to get. Used to filter the list of tags. To specify more than one tag, include the _tag_id_ parameter for each tag to get. For example, `tag_id=1234&tag_id=5678`. The maximum number of IDs you may specify is 100\. Ignores invalid IDs but not duplicate IDs.
- `first` in `query` (integer): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100\. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): The list of stream tags that the broadcaster can apply to their channel.
  - `tag_id` (string, required): An ID that identifies this tag.
  - `is_auto` (boolean, required): A Boolean value that determines whether the tag is an automatic tag. An automatic tag is one that Twitch adds to the stream. Broadcasters may not add automatic tags to their channel. The value is **true** if the tag is an automatic tag; otherwise, **false**.
  - `localization_names` (object, required): A dictionary that contains the localized names of the tag. The key is in the form, <locale>-<coutry/region>. For example, en-us. The value is the localized name.
    - `<key>` (string): 
  - `localization_descriptions` (object, required): A dictionary that contains the localized descriptions of the tag. The key is in the form, <locale>-<coutry/region>. For example, en-us. The value is the localized description.
    - `<key>` (string): 
- `pagination` (object): The information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Set the request’s _after_ query parameter to this value to page forwards through the results.

Error codes: 400, 401
