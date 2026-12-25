## GET https://api.twitch.tv/helix/charity/campaigns

Gets information about the charity campaign that a broadcaster is running. For example, the campaign’s fundraising goal and the current amount of donations. To receive events when progress is made towards the campaign’s goal or the broadcaster changes the fundraising goal, subscribe to the channel.charity_campaign.progress subscription type. __Authorization:__ Requires a user access token that includes the **channel:read:charity** scope.

Scopes listed: channel:read:charity

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that’s currently running a charity campaign. This ID must match the user ID in the access token.

### Response 200
- `data` (array of object, required): A list that contains the charity campaign that the broadcaster is currently running. The list is empty if the broadcaster is not running a charity campaign; the campaign information is not available after the campaign ends.
  - `id` (string, required): An ID that identifies the charity campaign.
  - `broadcaster_id` (string, required): An ID that identifies the broadcaster that’s running the campaign.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `charity_name` (string, required): The charity’s name.
  - `charity_description` (string, required): A description of the charity.
  - `charity_logo` (string, required): A URL to an image of the charity’s logo. The image’s type is PNG and its size is 100px X 100px.
  - `charity_website` (string, required): A URL to the charity’s website.
  - `current_amount` (object, required): The current amount of donations that the campaign has received.
    - `value` (integer, required): The monetary amount. The amount is specified in the currency’s minor unit. For example, the minor units for USD is cents, so if the amount is $5.50 USD, `value` is set to 550.
    - `decimal_places` (integer, required): The number of decimal places used by the currency. For example, USD uses two decimal places. Use this number to translate `value` from minor units to major units by using the formula: `value / 10^decimal_places`
    - `currency` (string, required): The ISO-4217 three-letter currency code that identifies the type of currency in `value`.
  - `target_amount` (object, required): The campaign’s fundraising goal. This field is **null** if the broadcaster has not defined a fundraising goal.
    - `value` (integer, required): The monetary amount. The amount is specified in the currency’s minor unit. For example, the minor units for USD is cents, so if the amount is $5.50 USD, `value` is set to 550.
    - `decimal_places` (integer, required): The number of decimal places used by the currency. For example, USD uses two decimal places. Use this number to translate `value` from minor units to major units by using the formula: `value / 10^decimal_places`
    - `currency` (string, required): The ISO-4217 three-letter currency code that identifies the type of currency in `value`.

Error codes: 400, 401, 403

## GET https://api.twitch.tv/helix/charity/donations

Gets the list of donations that users have made to the broadcaster’s active charity campaign. To receive events as donations occur, subscribe to the channel.charity_campaign.donate subscription type. __Authorization:__ Requires a user access token that includes the **channel:read:charity** scope.

Scopes listed: channel:read:charity

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that’s currently running a charity campaign. This ID must match the user ID in the access token.
- `first` in `query` (integer): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100\. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): A list that contains the donations that users have made to the broadcaster’s charity campaign. The list is empty if the broadcaster is not currently running a charity campaign; the donation information is not available after the campaign ends.
  - `id` (string, required): An ID that identifies the donation. The ID is unique across campaigns.
  - `campaign_id` (string, required): An ID that identifies the charity campaign that the donation applies to.
  - `user_id` (string, required): An ID that identifies a user that donated money to the campaign.
  - `user_login` (string, required): The user’s login name.
  - `user_name` (string, required): The user’s display name.
  - `amount` (object, required): An object that contains the amount of money that the user donated.
    - `value` (integer, required): The monetary amount. The amount is specified in the currency’s minor unit. For example, the minor units for USD is cents, so if the amount is $5.50 USD, `value` is set to 550.
    - `decimal_places` (integer, required): The number of decimal places used by the currency. For example, USD uses two decimal places. Use this number to translate `value` from minor units to major units by using the formula: `value / 10^decimal_places`
    - `currency` (string, required): The ISO-4217 three-letter currency code that identifies the type of currency in `value`.
- `pagination` (object): An object that contains the information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s _after_ query parameter.

Error codes: 400, 401, 403
