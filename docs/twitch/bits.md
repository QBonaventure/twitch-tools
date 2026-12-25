## GET https://api.twitch.tv/helix/bits/leaderboard

Gets the Bits leaderboard for the authenticated broadcaster. __Authorization:__ Requires a user access token that includes the **bits:read** scope.

Scopes listed: bits:read

### Parameters
- `count` in `query` (integer): The number of results to return. The minimum count is 1 and the maximum is 100\. The default is 10.
- `period` in `query` (string): The time period over which data is aggregated (uses the PST time zone). Possible values are: * day — A day spans from 00:00:00 on the day specified in _started_at_ and runs through 00:00:00 of the next day. * week — A week spans from 00:00:00 on the Monday of the week specified in _started_at_ and runs through 00:00:00 of the next Monday. * month — A month spans from 00:00:00 on the first day of the month specified in _started_at_ and runs through 00:00:00 of the first day of the next month. * year — A year spans from 00:00:00 on the first day of the year specified in _started_at_ and runs through 00:00:00 of the first day of the next year. * all — Default. The lifetime of the broadcaster's channel. Values: "day", "week", "month", "year", "all"
- `started_at` in `query` (string): The start date, in RFC3339 format, used for determining the aggregation period. Specify this parameter only if you specify the _period_ query parameter. The start date is ignored if _period_ is all. Note that the date is converted to PST before being used, so if you set the start time to `2022-01-01T00:00:00.0Z` and _period_ to month, the actual reporting period is December 2021, not January 2022\. If you want the reporting period to be January 2022, you must set the start time to `2022-01-01T08:00:00.0Z` or `2022-01-01T00:00:00.0-08:00`. If your start date uses the ‘+’ offset operator (for example, `2022-01-01T00:00:00.0+05:00`), you must URL encode the start date.
- `user_id` in `query` (string): An ID that identifies a user that cheered bits in the channel. If _count_ is greater than 1, the response may include users ranked above and below the specified user. To get the leaderboard’s top leaders, don’t specify a user ID.

### Response 200
- `data` (array of object, required): A list of leaderboard leaders. The leaders are returned in rank order by how much they’ve cheered. The array is empty if nobody has cheered bits.
  - `user_id` (string, required): An ID that identifies a user on the leaderboard.
  - `user_login` (string, required): The user’s login name.
  - `user_name` (string, required): The user’s display name.
  - `rank` (integer, required): The user’s position on the leaderboard.
  - `score` (integer, required): The number of Bits the user has cheered.
- `date_range` (object, required): The reporting window’s start and end dates, in RFC3339 format. The dates are calculated by using the _started_at_ and _period_ query parameters. If you don’t specify the _started_at_ query parameter, the fields contain empty strings.
  - `started_at` (string, required): The reporting window’s start date.
  - `ended_at` (string, required): The reporting window’s end date.
- `total` (integer, required): The number of ranked users in `data`. This is the value in the _count_ query parameter or the total number of entries on the leaderboard, whichever is less.

Error codes: 400, 401

## GET https://api.twitch.tv/helix/bits/cheermotes

Gets a list of Cheermotes that users can use to cheer Bits in any Bits-enabled channel’s chat room. Cheermotes are animated emotes that viewers can assign Bits to. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `broadcaster_id` in `query` (string): The ID of the broadcaster whose custom Cheermotes you want to get. Specify the broadcaster’s ID if you want to include the broadcaster’s Cheermotes in the response (not all broadcasters upload Cheermotes). If not specified, the response contains only global Cheermotes. If the broadcaster uploaded Cheermotes, the `type` field in the response is set to **channel_custom**.

### Response 200
- `data` (array of object, required): The list of Cheermotes. The list is in ascending order by the `order` field’s value.
  - `prefix` (string, required): The name portion of the Cheermote string that you use in chat to cheer Bits. The full Cheermote string is the concatenation of {prefix} + {number of Bits}. For example, if the prefix is “Cheer” and you want to cheer 100 Bits, the full Cheermote string is Cheer100\. When the Cheermote string is entered in chat, Twitch converts it to the image associated with the Bits tier that was cheered.
  - `tiers` (array of object, required): A list of tier levels that the Cheermote supports. Each tier identifies the range of Bits that you can cheer at that tier level and an image that graphically identifies the tier level.
    - `min_bits` (integer, required): The minimum number of Bits that you must cheer at this tier level. The maximum number of Bits that you can cheer at this level is determined by the required minimum Bits of the next tier level minus 1\. For example, if `min_bits` is 1 and `min_bits` for the next tier is 100, the Bits range for this tier level is 1 through 99\. The minimum Bits value of the last tier is the maximum number of Bits you can cheer using this Cheermote. For example, 10000.
    - `id` (string, required): The tier level. Possible tiers are: * 1 * 100 * 500 * 1000 * 5000 * 10000 * 100000 Values: "1", "100", "500", "1000", "5000", "10000", "100000"
    - `color` (string, required): The hex code of the color associated with this tier level (for example, #979797).
    - `images` (object, required): 
      - `light` (object): 
        - `animated` (object): 
          - `1` (string): 
          - `2` (string): 
          - `3` (string): 
          - `4` (string): 
          - `1.5` (string): 
        - `static` (object): 
          - `1` (string): 
          - `2` (string): 
          - `3` (string): 
          - `4` (string): 
          - `1.5` (string): 
      - `dark` (object): 
        - `animated` (object): 
          - `1` (string): 
          - `2` (string): 
          - `3` (string): 
          - `4` (string): 
          - `1.5` (string): 
        - `static` (object): 
          - `1` (string): 
          - `2` (string): 
          - `3` (string): 
          - `4` (string): 
          - `1.5` (string): 
    - `can_cheer` (boolean, required): A Boolean value that determines whether users can cheer at this tier level.
    - `show_in_bits_card` (boolean, required): A Boolean value that determines whether this tier level is shown in the Bits card. Is **true** if this tier level is shown in the Bits card.
  - `type` (string, required): The type of Cheermote. Possible values are: * global_first_party — A Twitch-defined Cheermote that is shown in the Bits card. * global_third_party — A Twitch-defined Cheermote that is not shown in the Bits card. * channel_custom — A broadcaster-defined Cheermote. * display_only — Do not use; for internal use only. * sponsored — A sponsor-defined Cheermote. When used, the sponsor adds additional Bits to the amount that the user cheered. For example, if the user cheered Terminator100, the broadcaster might receive 110 Bits, which includes the sponsor's 10 Bits contribution. Values: "global_first_party", "global_third_party", "channel_custom", "display_only", "sponsored"
  - `order` (integer, required): The order that the Cheermotes are shown in the Bits card. The numbers may not be consecutive. For example, the numbers may jump from 1 to 7 to 13\. The order numbers are unique within a Cheermote type (for example, global_first_party) but may not be unique amongst all Cheermotes in the response.
  - `last_updated` (string, required): The date and time, in RFC3339 format, when this Cheermote was last updated.
  - `is_charitable` (boolean, required): A Boolean value that indicates whether this Cheermote provides a charitable contribution match during charity campaigns.

Error codes: 401

## GET https://api.twitch.tv/helix/bits/custom_power_ups

NEW Gets a list of custom Power-ups that the specified broadcaster created. **NOTE**: A channel may offer a maximum of 50 custom Power-ups, which includes both enabled and disabled Power-ups. __Authorization:__ Requires a user access token that includes the **bits:read** scope.

Scopes listed: bits:read

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose custom Power-ups you want to get. This ID must match the user ID found in the OAuth token.
- `id` in `query` (array of string): A list of IDs to filter the Power-ups by. To specify more than one ID, include this parameter for each Power-up you want to get. For example, `id=1234&id=5678`. You may specify a maximum of 50 IDs. Duplicate IDs are ignored. The response contains only the IDs that were found. If none of the IDs were found, the response is 404 Not Found.

### Response 200
- `data` (array of object, required): A list of custom Power-ups. The list is in ascending order by `id`. If the broadcaster hasn’t created custom Power-ups, the list is empty.
  - `broadcaster_id` (string, required): The ID that uniquely identifies the broadcaster.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `id` (string, required): The ID that uniquely identifies this custom Power-up.
  - `title` (string, required): The title of the custom Power-up.
  - `prompt` (string, required): The prompt shown to the viewer when they redeem the custom Power-up if user input is required (see the `is_user_input_required` field).
  - `bits` (integer, required): The amount of Bits for the custom Power-up.
  - `image` (object, required): A set of custom images for the custom Power-up. This field is **null** if the broadcaster didn’t upload images.
    - `url_1x` (string, required): The URL to a small version of the image.
    - `url_2x` (string, required): The URL to a medium version of the image.
    - `url_4x` (string, required): The URL to a large version of the image.
  - `default_image` (object, required): A set of default images for the custom Power-up.
    - `url_1x` (string, required): The URL to a small version of the image.
    - `url_2x` (string, required): The URL to a medium version of the image.
    - `url_4x` (string, required): The URL to a large version of the image.
  - `background_color` (string, required): The background color to use for the custom Power-up. The color is in Hex format (for example, #00E5CB).
  - `is_enabled` (boolean, required): A Boolean value that determines whether the custom Power-up is enabled. Is **true** if enabled; otherwise, **false**. Disabled custom Power-ups aren’t shown to the user.
  - `is_user_input_required` (boolean, required): A Boolean value that determines whether the user must enter information when redeeming the custom Power-up. Is **true** if the user is prompted.
  - `max_per_stream_setting` (object, required): The settings used to determine whether to apply a maximum to the number of redemptions allowed per live stream.
    - `is_enabled` (boolean, required): A Boolean value that determines whether the custom Power-up applies a limit on the number of redemptions allowed per live stream. Is **true** if the custom Power-up applies a limit.
    - `max_per_stream` (integer, required): The maximum number of redemptions allowed per live stream.
  - `max_per_user_per_stream_setting` (object, required): The settings used to determine whether to apply a maximum to the number of redemptions allowed per user per live stream.
    - `is_enabled` (boolean, required): A Boolean value that determines whether the custom Power-up applies a limit on the number of redemptions allowed per user per live stream. Is **true** if the custom Power-up applies a limit.
    - `max_per_user_per_stream` (integer, required): The maximum number of redemptions allowed per user per live stream.
  - `global_cooldown_setting` (object, required): The settings used to determine whether to apply a cooldown period between redemptions and the length of the cooldown.
    - `is_enabled` (boolean, required): A Boolean value that determines whether to apply a cooldown period. Is **true** if a cooldown period is enabled.
    - `global_cooldown_seconds` (integer, required): The cooldown period, in seconds.
  - `is_paused` (boolean, required): A Boolean value that determines whether the custom Power-up is currently paused. Is **true** if the custom Power-up is paused. Viewers can’t redeem paused custom Power-ups.
  - `is_in_stock` (boolean, required): A Boolean value that determines whether the custom Power-up is currently in stock. Is **true** if the custom Power-up is in stock. Viewers can’t redeem out of stock custom Power-ups.
  - `redemptions_redeemed_current_stream` (integer, required): The number of redemptions redeemed during the current live stream. The number counts against the `max_per_stream_setting` limit. This field is **null** if the broadcaster’s stream isn’t live or _max_per_stream_setting_ isn’t enabled.
  - `cooldown_expires_at` (string, required): The timestamp of when the cooldown period expires. Is **null** if the custom Power-up isn’t in a cooldown state. See the `global_cooldown_setting` field.

Error codes: 400, 401, 403, 404, 500

## GET https://api.twitch.tv/helix/bits/extensions

Gets the list of Bits products that belongs to the extension. The client ID in the app access token identifies the extension. __Authorization:__ Requires an app access token. The client ID in the app access token must be the extension’s client ID.

### Parameters
- `should_include_all` in `query` (boolean): A Boolean value that determines whether to include disabled or expired Bits products in the response. The default is **false**.

### Response 200
- `data` (array of object, required): A list of Bits products that the extension created. The list is in ascending SKU order. The list is empty if the extension hasn’t created any products or they’re all expired or disabled.
  - `sku` (string, required): The product's SKU. The SKU is unique across an extension's products.
  - `cost` (object, required): An object that contains the product's cost information.
    - `amount` (integer, required): The product's price.
    - `type` (string, required): The type of currency. Possible values are: * bits Values: "bits"
  - `in_development` (boolean, required): A Boolean value that indicates whether the product is in development. If **true**, the product is not available for public use.
  - `display_name` (string, required): The product's name as displayed in the extension.
  - `expiration` (string, required): The date and time, in RFC3339 format, when the product expires.
  - `is_broadcast` (boolean, required): A Boolean value that determines whether Bits product purchase events are broadcast to all instances of an extension on a channel. The events are broadcast via the `onTransactionComplete` helper callback. Is **true** if the event is broadcast to all instances.

Error codes: 400, 401

## PUT https://api.twitch.tv/helix/bits/extensions

Adds or updates a Bits product that the extension created. If the SKU doesn’t exist, the product is added. You may update all fields except the `sku` field. __Authorization:__ Requires an app access token. The client ID in the app access token must match the extension’s client ID.

### Request body
- `sku` (string, required): The product's SKU. The SKU must be unique within an extension. The product's SKU cannot be changed. The SKU may contain only alphanumeric characters, dashes (-), underscores (_), and periods (.) and is limited to a maximum of 255 characters. No spaces.
- `cost` (object, required): An object that contains the product's cost information.
  - `amount` (integer, required): The product's price.
  - `type` (string, required): The type of currency. Possible values are: * bits — The minimum price is 1 and the maximum is 10000. Values: "bits"
- `display_name` (string, required): The product's name as displayed in the extension. The maximum length is 255 characters.
- `in_development` (boolean): A Boolean value that indicates whether the product is in development. Set to **true** if the product is in development and not available for public use. The default is **false**.
- `expiration` (string): The date and time, in RFC3339 format, when the product expires. If not set, the product does not expire. To disable the product, set the expiration date to a date in the past.
- `is_broadcast` (boolean): A Boolean value that determines whether Bits product purchase events are broadcast to all instances of the extension on a channel. The events are broadcast via the `onTransactionComplete` helper callback. The default is **false**.

### Response 200
- `data` (array of object, required): A list of Bits products that the extension created. The list is in ascending SKU order. The list is empty if the extension hasn't created any products or they're all expired or disabled.
  - `sku` (string, required): The product's SKU. The SKU is unique across an extension's products.
  - `cost` (object, required): An object that contains the product's cost information.
    - `amount` (integer, required): The product's price.
    - `type` (string, required): The type of currency. Possible values are: * bits Values: "bits"
  - `in_development` (boolean, required): A Boolean value that indicates whether the product is in development. If **true**, the product is not available for public use.
  - `display_name` (string, required): The product's name as displayed in the extension.
  - `expiration` (string, required): The date and time, in RFC3339 format, when the product expires.
  - `is_broadcast` (boolean, required): A Boolean value that determines whether Bits product purchase events are broadcast to all instances of an extension on a channel. The events are broadcast via the `onTransactionComplete` helper callback. Is **true** if the event is broadcast to all instances.

Error codes: 400, 401
