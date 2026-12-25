## POST https://api.twitch.tv/helix/channel_points/custom_rewards

Creates a Custom Reward in the broadcaster’s channel. The maximum number of custom rewards per channel is 50, which includes both enabled and disabled rewards. __Authorization:__ Requires a user access token that includes the **channel:manage:redemptions** scope.

Scopes listed: channel:manage:redemptions

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster to add the custom reward to. This ID must match the user ID found in the OAuth token.

### Request body
- `title` (string, required): The custom reward’s title. The title may contain a maximum of 45 characters and it must be unique amongst all of the broadcaster’s custom rewards.
- `cost` (integer, required): The cost of the reward, in Channel Points. The minimum is 1 point.
- `prompt` (string): The prompt shown to the viewer when they redeem the reward. Specify a prompt if `is_user_input_required` is **true**. The prompt is limited to a maximum of 200 characters.
- `is_enabled` (boolean): A Boolean value that determines whether the reward is enabled. Viewers see only enabled rewards. The default is **true**.
- `background_color` (string): The background color to use for the reward. Specify the color using Hex format (for example, #9147FF).
- `is_user_input_required` (boolean): A Boolean value that determines whether the user needs to enter information when redeeming the reward. See the `prompt` field. The default is **false**.
- `is_max_per_stream_enabled` (boolean): A Boolean value that determines whether to limit the maximum number of redemptions allowed per live stream (see the `max_per_stream` field). The default is **false**.
- `max_per_stream` (integer): The maximum number of redemptions allowed per live stream. Applied only if `is_max_per_stream_enabled` is **true**. The minimum value is 1.
- `is_max_per_user_per_stream_enabled` (boolean): A Boolean value that determines whether to limit the maximum number of redemptions allowed per user per stream (see the `max_per_user_per_stream` field). The default is **false**.
- `max_per_user_per_stream` (integer): The maximum number of redemptions allowed per user per stream. Applied only if `is_max_per_user_per_stream_enabled` is **true**. The minimum value is 1.
- `is_global_cooldown_enabled` (boolean): A Boolean value that determines whether to apply a cooldown period between redemptions (see the `global_cooldown_seconds` field for the duration of the cooldown period). The default is **false**.
- `global_cooldown_seconds` (integer): The cooldown period, in seconds. Applied only if the `is_global_cooldown_enabled` field is **true**. The minimum value is 1; however, the minimum value is 60 for it to be shown in the Twitch UX.
- `should_redemptions_skip_request_queue` (boolean): A Boolean value that determines whether redemptions should be set to FULFILLED status immediately when a reward is redeemed. If **false**, status is set to UNFULFILLED and follows the normal request queue process. The default is **false**.

### Response 200
- `data` (array of object, required): A list that contains the single custom reward you created.
  - `broadcaster_id` (string, required): The ID that uniquely identifies the broadcaster.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `id` (string, required): The ID that uniquely identifies this custom reward.
  - `title` (string, required): The title of the reward.
  - `prompt` (string, required): The prompt shown to the viewer when they redeem the reward if user input is required. See the `is_user_input_required` field.
  - `cost` (integer, required): The cost of the reward in Channel Points.
  - `image` (object, required): A set of custom images for the reward. This field is **null** if the broadcaster didn’t upload images.
    - `url_1x` (string, required): The URL to a small version of the image.
    - `url_2x` (string, required): The URL to a medium version of the image.
    - `url_4x` (string, required): The URL to a large version of the image.
  - `default_image` (object, required): A set of default images for the reward.
    - `url_1x` (string, required): The URL to a small version of the image.
    - `url_2x` (string, required): The URL to a medium version of the image.
    - `url_4x` (string, required): The URL to a large version of the image.
  - `background_color` (string, required): The background color to use for the reward. The color is in Hex format (for example, #00E5CB).
  - `is_enabled` (boolean, required): A Boolean value that determines whether the reward is enabled. Is **true** if enabled; otherwise, **false**. Disabled rewards aren’t shown to the user.
  - `is_user_input_required` (boolean, required): A Boolean value that determines whether the user must enter information when they redeem the reward. Is **true** if the user is prompted.
  - `max_per_stream_setting` (object, required): The settings used to determine whether to apply a maximum to the number of redemptions allowed per live stream.
    - `is_enabled` (boolean, required): A Boolean value that determines whether the reward applies a limit on the number of redemptions allowed per live stream. Is **true** if the reward applies a limit.
    - `max_per_stream` (integer, required): The maximum number of redemptions allowed per live stream.
  - `max_per_user_per_stream_setting` (object, required): The settings used to determine whether to apply a maximum to the number of redemptions allowed per user per live stream.
    - `is_enabled` (boolean, required): A Boolean value that determines whether the reward applies a limit on the number of redemptions allowed per user per live stream. Is **true** if the reward applies a limit.
    - `max_per_user_per_stream` (integer, required): The maximum number of redemptions allowed per user per live stream.
  - `global_cooldown_setting` (object, required): The settings used to determine whether to apply a cooldown period between redemptions and the length of the cooldown.
    - `is_enabled` (boolean, required): A Boolean value that determines whether to apply a cooldown period. Is **true** if a cooldown period is enabled.
    - `global_cooldown_seconds` (integer, required): The cooldown period, in seconds.
  - `is_paused` (boolean, required): A Boolean value that determines whether the reward is currently paused. Is **true** if the reward is paused. Viewers can’t redeem paused rewards.
  - `is_in_stock` (boolean, required): A Boolean value that determines whether the reward is currently in stock. Is **true** if the reward is in stock. Viewers can’t redeem out of stock rewards.
  - `should_redemptions_skip_request_queue` (boolean, required): A Boolean value that determines whether redemptions should be set to FULFILLED status immediately when a reward is redeemed. If **false**, status is set to UNFULFILLED and follows the normal request queue process.
  - `redemptions_redeemed_current_stream` (integer, required): The number of redemptions redeemed during the current live stream. The number counts against the `max_per_stream_setting` limit. This field is **null** if the broadcaster’s stream isn’t live or _max_per_stream_setting_ isn’t enabled.
  - `cooldown_expires_at` (string, required): The timestamp of when the cooldown period expires. Is **null** if the reward isn’t in a cooldown state. See the `global_cooldown_setting` field.

Error codes: 400, 401, 403, 500

## DELETE https://api.twitch.tv/helix/channel_points/custom_rewards

Deletes a custom reward that the broadcaster created. The app used to create the reward is the only app that may delete it. If the reward’s redemption status is UNFULFILLED at the time the reward is deleted, its redemption status is marked as FULFILLED. __Authorization:__ Requires a user access token that includes the **channel:manage:redemptions** scope.

Scopes listed: channel:manage:redemptions

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that created the custom reward. This ID must match the user ID found in the OAuth token.
- `id` in `query` (string, required): The ID of the custom reward to delete.

### Response 204

Error codes: 400, 401, 403, 404, 500

## GET https://api.twitch.tv/helix/channel_points/custom_rewards

Gets a list of custom rewards that the specified broadcaster created. **NOTE**: A channel may offer a maximum of 50 rewards, which includes both enabled and disabled rewards. __Authorization:__ Requires a user access token that includes the **channel:read:redemptions** or **channel:manage:redemptions** scope.

Scopes listed: channel:manage:redemptions, channel:read:redemptions

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose custom rewards you want to get. This ID must match the user ID found in the OAuth token.
- `id` in `query` (array of string): A list of IDs to filter the rewards by. To specify more than one ID, include this parameter for each reward you want to get. For example, `id=1234&id=5678`. You may specify a maximum of 50 IDs. Duplicate IDs are ignored. The response contains only the IDs that were found. If none of the IDs were found, the response is 404 Not Found.
- `only_manageable_rewards` in `query` (boolean): A Boolean value that determines whether the response contains only the custom rewards that the app may manage (the app is identified by the ID in the Client-Id header). Set to **true** to get only the custom rewards that the app may manage. The default is **false**.

### Response 200
- `data` (array of object, required): A list of custom rewards. The list is in ascending order by `id`. If the broadcaster hasn’t created custom rewards, the list is empty.
  - `broadcaster_id` (string, required): The ID that uniquely identifies the broadcaster.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `id` (string, required): The ID that uniquely identifies this custom reward.
  - `title` (string, required): The title of the reward.
  - `prompt` (string, required): The prompt shown to the viewer when they redeem the reward if user input is required. See the `is_user_input_required` field.
  - `cost` (integer, required): The cost of the reward in Channel Points.
  - `image` (object, required): A set of custom images for the reward. This field is **null** if the broadcaster didn’t upload images.
    - `url_1x` (string, required): The URL to a small version of the image.
    - `url_2x` (string, required): The URL to a medium version of the image.
    - `url_4x` (string, required): The URL to a large version of the image.
  - `default_image` (object, required): A set of default images for the reward.
    - `url_1x` (string, required): The URL to a small version of the image.
    - `url_2x` (string, required): The URL to a medium version of the image.
    - `url_4x` (string, required): The URL to a large version of the image.
  - `background_color` (string, required): The background color to use for the reward. The color is in Hex format (for example, #00E5CB).
  - `is_enabled` (boolean, required): A Boolean value that determines whether the reward is enabled. Is **true** if enabled; otherwise, **false**. Disabled rewards aren’t shown to the user.
  - `is_user_input_required` (boolean, required): A Boolean value that determines whether the user must enter information when they redeem the reward. Is **true** if the user is prompted.
  - `max_per_stream_setting` (object, required): The settings used to determine whether to apply a maximum to the number of redemptions allowed per live stream.
    - `is_enabled` (boolean, required): A Boolean value that determines whether the reward applies a limit on the number of redemptions allowed per live stream. Is **true** if the reward applies a limit.
    - `max_per_stream` (integer, required): The maximum number of redemptions allowed per live stream.
  - `max_per_user_per_stream_setting` (object, required): The settings used to determine whether to apply a maximum to the number of redemptions allowed per user per live stream.
    - `is_enabled` (boolean, required): A Boolean value that determines whether the reward applies a limit on the number of redemptions allowed per user per live stream. Is **true** if the reward applies a limit.
    - `max_per_user_per_stream` (integer, required): The maximum number of redemptions allowed per user per live stream.
  - `global_cooldown_setting` (object, required): The settings used to determine whether to apply a cooldown period between redemptions and the length of the cooldown.
    - `is_enabled` (boolean, required): A Boolean value that determines whether to apply a cooldown period. Is **true** if a cooldown period is enabled.
    - `global_cooldown_seconds` (integer, required): The cooldown period, in seconds.
  - `is_paused` (boolean, required): A Boolean value that determines whether the reward is currently paused. Is **true** if the reward is paused. Viewers can’t redeem paused rewards.
  - `is_in_stock` (boolean, required): A Boolean value that determines whether the reward is currently in stock. Is **true** if the reward is in stock. Viewers can’t redeem out of stock rewards.
  - `should_redemptions_skip_request_queue` (boolean, required): A Boolean value that determines whether redemptions should be set to FULFILLED status immediately when a reward is redeemed. If **false**, status is set to UNFULFILLED and follows the normal request queue process.
  - `redemptions_redeemed_current_stream` (integer, required): The number of redemptions redeemed during the current live stream. The number counts against the `max_per_stream_setting` limit. This field is **null** if the broadcaster’s stream isn’t live or _max_per_stream_setting_ isn’t enabled.
  - `cooldown_expires_at` (string, required): The timestamp of when the cooldown period expires. Is **null** if the reward isn’t in a cooldown state. See the `global_cooldown_setting` field.

Error codes: 400, 401, 403, 404, 500

## PATCH https://api.twitch.tv/helix/channel_points/custom_rewards

Updates a custom reward. The app used to create the reward is the only app that may update the reward. __Authorization:__ Requires a user access token that includes the **channel:manage:redemptions** scope. __Request Body:__ The body of the request should contain only the fields you’re updating.

Scopes listed: channel:manage:redemptions

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that’s updating the reward. This ID must match the user ID found in the OAuth token.
- `id` in `query` (string, required): The ID of the reward to update.

### Request body
- `title` (string): The reward’s title. The title may contain a maximum of 45 characters and it must be unique amongst all of the broadcaster’s custom rewards.
- `prompt` (string): The prompt shown to the viewer when they redeem the reward. Specify a prompt if `is_user_input_required` is **true**. The prompt is limited to a maximum of 200 characters.
- `cost` (integer): The cost of the reward, in channel points. The minimum is 1 point.
- `background_color` (string): The background color to use for the reward. Specify the color using Hex format (for example, \\#00E5CB).
- `is_enabled` (boolean): A Boolean value that indicates whether the reward is enabled. Set to **true** to enable the reward. Viewers see only enabled rewards.
- `is_user_input_required` (boolean): A Boolean value that determines whether users must enter information to redeem the reward. Set to **true** if user input is required. See the `prompt` field.
- `is_max_per_stream_enabled` (boolean): A Boolean value that determines whether to limit the maximum number of redemptions allowed per live stream (see the `max_per_stream` field). Set to **true** to limit redemptions.
- `max_per_stream` (integer): The maximum number of redemptions allowed per live stream. Applied only if `is_max_per_stream_enabled` is **true**. The minimum value is 1.
- `is_max_per_user_per_stream_enabled` (boolean): A Boolean value that determines whether to limit the maximum number of redemptions allowed per user per stream (see `max_per_user_per_stream`). The minimum value is 1\. Set to **true** to limit redemptions.
- `max_per_user_per_stream` (integer): The maximum number of redemptions allowed per user per stream. Applied only if `is_max_per_user_per_stream_enabled` is **true**.
- `is_global_cooldown_enabled` (boolean): A Boolean value that determines whether to apply a cooldown period between redemptions. Set to **true** to apply a cooldown period. For the duration of the cooldown period, see `global_cooldown_seconds`.
- `global_cooldown_seconds` (integer): The cooldown period, in seconds. Applied only if `is_global_cooldown_enabled` is **true**. The minimum value is 1; however, for it to be shown in the Twitch UX, the minimum value is 60.
- `is_paused` (boolean): A Boolean value that determines whether to pause the reward. Set to **true** to pause the reward. Viewers can’t redeem paused rewards..
- `should_redemptions_skip_request_queue` (boolean): A Boolean value that determines whether redemptions should be set to FULFILLED status immediately when a reward is redeemed. If **false**, status is set to UNFULFILLED and follows the normal request queue process.

### Response 200
- `data` (array of object, required): The list contains the single reward that you updated.
  - `broadcaster_id` (string, required): The ID that uniquely identifies the broadcaster.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `id` (string, required): The ID that uniquely identifies this custom reward.
  - `title` (string, required): The title of the reward.
  - `prompt` (string, required): The prompt shown to the viewer when they redeem the reward if user input is required. See the `is_user_input_required` field.
  - `cost` (integer, required): The cost of the reward in Channel Points.
  - `image` (object, required): A set of custom images for the reward. This field is **null** if the broadcaster didn’t upload images.
    - `url_1x` (string, required): The URL to a small version of the image.
    - `url_2x` (string, required): The URL to a medium version of the image.
    - `url_4x` (string, required): The URL to a large version of the image.
  - `default_image` (object, required): A set of default images for the reward.
    - `url_1x` (string, required): The URL to a small version of the image.
    - `url_2x` (string, required): The URL to a medium version of the image.
    - `url_4x` (string, required): The URL to a large version of the image.
  - `background_color` (string, required): The background color to use for the reward. The color is in Hex format (for example, #00E5CB).
  - `is_enabled` (boolean, required): A Boolean value that determines whether the reward is enabled. Is **true** if enabled; otherwise, **false**. Disabled rewards aren’t shown to the user.
  - `is_user_input_required` (boolean, required): A Boolean value that determines whether the user must enter information when they redeem the reward. Is **true** if the user is prompted.
  - `max_per_stream_setting` (object, required): The settings used to determine whether to apply a maximum to the number of redemptions allowed per live stream.
    - `is_enabled` (boolean, required): A Boolean value that determines whether the reward applies a limit on the number of redemptions allowed per live stream. Is **true** if the reward applies a limit.
    - `max_per_stream` (integer, required): The maximum number of redemptions allowed per live stream.
  - `max_per_user_per_stream_setting` (object, required): The settings used to determine whether to apply a maximum to the number of redemptions allowed per user per live stream.
    - `is_enabled` (boolean, required): A Boolean value that determines whether the reward applies a limit on the number of redemptions allowed per user per live stream. Is **true** if the reward applies a limit.
    - `max_per_user_per_stream` (integer, required): The maximum number of redemptions allowed per user per live stream.
  - `global_cooldown_setting` (object, required): The settings used to determine whether to apply a cooldown period between redemptions and the length of the cooldown.
    - `is_enabled` (boolean, required): A Boolean value that determines whether to apply a cooldown period. Is **true** if a cooldown period is enabled.
    - `global_cooldown_seconds` (integer, required): The cooldown period, in seconds.
  - `is_paused` (boolean, required): A Boolean value that determines whether the reward is currently paused. Is **true** if the reward is paused. Viewers can’t redeem paused rewards.
  - `is_in_stock` (boolean, required): A Boolean value that determines whether the reward is currently in stock. Is **true** if the reward is in stock. Viewers can’t redeem out of stock rewards.
  - `should_redemptions_skip_request_queue` (boolean, required): A Boolean value that determines whether redemptions should be set to FULFILLED status immediately when a reward is redeemed. If **false**, status is set to UNFULFILLED and follows the normal request queue process.
  - `redemptions_redeemed_current_stream` (integer, required): The number of redemptions redeemed during the current live stream. The number counts against the `max_per_stream_setting` limit. This field is **null** if the broadcaster’s stream isn’t live or _max_per_stream_setting_ isn’t enabled.
  - `cooldown_expires_at` (string, required): The timestamp of when the cooldown period expires. Is **null** if the reward isn’t in a cooldown state. See the `global_cooldown_setting` field.

Error codes: 400, 401, 403, 404, 500

## GET https://api.twitch.tv/helix/channel_points/custom_rewards/redemptions

Gets a list of redemptions for the specified custom reward. The app used to create the reward is the only app that may get the redemptions. __Authorization:__ Requires a user access token that includes the **channel:read:redemptions** or **channel:manage:redemptions** scope.

Scopes listed: channel:manage:redemptions, channel:read:redemptions

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the custom reward. This ID must match the user ID found in the user OAuth token.
- `reward_id` in `query` (string, required): The ID that identifies the custom reward whose redemptions you want to get.
- `status` in `query` (string): The status of the redemptions to return. The possible case-sensitive values are: * CANCELED * FULFILLED * UNFULFILLED **NOTE**: This field is required only if you don’t specify the _id_ query parameter. **NOTE**: Canceled and fulfilled redemptions are returned for only a few days after they’re canceled or fulfilled. Values: "CANCELED", "FULFILLED", "UNFULFILLED"
- `id` in `query` (array of string): A list of IDs to filter the redemptions by. To specify more than one ID, include this parameter for each redemption you want to get. For example, `id=1234&id=5678`. You may specify a maximum of 50 IDs. Duplicate IDs are ignored. The response contains only the IDs that were found. If none of the IDs were found, the response is 404 Not Found.
- `sort` in `query` (string): The order to sort redemptions by. The possible case-sensitive values are: * OLDEST * NEWEST The default is OLDEST. Values: "OLDEST", "NEWEST"
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read more
- `first` in `query` (integer): The maximum number of redemptions to return per page in the response. The minimum page size is 1 redemption per page and the maximum is 50\. The default is 20.

### Response 200
- `data` (array of object, required): The list of redemptions for the specified reward. The list is empty if there are no redemptions that match the redemption criteria.
  - `broadcaster_id` (string, required): The ID that uniquely identifies the broadcaster.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `id` (string, required): The ID that uniquely identifies this redemption..
  - `user_id` (string, required): The ID of the user that redeemed the reward.
  - `user_name` (string, required): The user’s display name.
  - `user_login` (string, required): The user’s login name.
  - `reward` (object, required): An object that describes the reward that the user redeemed.
    - `id` (string, required): The ID that uniquely identifies the reward.
    - `title` (string, required): The reward’s title.
    - `prompt` (string, required): The prompt displayed to the viewer if user input is required.
    - `cost` (integer, required): The reward’s cost, in Channel Points.
  - `user_input` (string, required): The text that the user entered at the prompt when they redeemed the reward; otherwise, an empty string if user input was not required.
  - `status` (string, required): The state of the redemption. Possible values are: * CANCELED * FULFILLED * UNFULFILLED Values: "CANCELED", "FULFILLED", "UNFULFILLED"
  - `redeemed_at` (string, required): The date and time of when the reward was redeemed, in RFC3339 format.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through.Read More
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s _after_ query parameter.

Error codes: 400, 401, 403, 404, 500

## PATCH https://api.twitch.tv/helix/channel_points/custom_rewards/redemptions

Updates a redemption’s status. You may update a redemption only if its status is UNFULFILLED. The app used to create the reward is the only app that may update the redemption. __Authorization:__ Requires a user access token that includes the **channel:manage:redemptions** scope.

Scopes listed: channel:manage:redemptions

### Parameters
- `id` in `query` (array of string, required): A list of IDs that identify the redemptions to update. To specify more than one ID, include this parameter for each redemption you want to update. For example, `id=1234&id=5678`. You may specify a maximum of 50 IDs.
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that’s updating the redemption. This ID must match the user ID in the user access token.
- `reward_id` in `query` (string, required): The ID that identifies the reward that’s been redeemed.

### Request body
- `status` (string, required): The status to set the redemption to. Possible values are: * CANCELED * FULFILLED Setting the status to CANCELED refunds the user’s channel points. Values: "CANCELED", "FULFILLED"

### Response 200
- `data` (array of object, required): The list contains the single redemption that you updated.
  - `broadcaster_id` (string, required): The ID that uniquely identifies the broadcaster.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `id` (string, required): The ID that uniquely identifies this redemption..
  - `user_id` (string, required): The ID of the user that redeemed the reward.
  - `user_name` (string, required): The user’s display name.
  - `user_login` (string, required): The user’s login name.
  - `reward` (object, required): An object that describes the reward that the user redeemed.
    - `id` (string, required): The ID that uniquely identifies the reward.
    - `title` (string, required): The reward’s title.
    - `prompt` (string, required): The prompt displayed to the viewer if user input is required.
    - `cost` (integer, required): The reward’s cost, in Channel Points.
  - `user_input` (string, required): The text that the user entered at the prompt when they redeemed the reward; otherwise, an empty string if user input was not required.
  - `status` (string, required): The state of the redemption. Possible values are: * CANCELED * FULFILLED * UNFULFILLED Values: "CANCELED", "FULFILLED", "UNFULFILLED"
  - `redeemed_at` (string, required): The date and time of when the reward was redeemed, in RFC3339 format.

Error codes: 400, 401, 403, 404, 500
