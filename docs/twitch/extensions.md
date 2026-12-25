## GET https://api.twitch.tv/helix/extensions/transactions

Gets an extension’s list of transactions. A transaction records the exchange of a currency (for example, Bits) for a digital product. __Authorization:__ Requires an app access token.

### Parameters
- `extension_id` in `query` (string, required): The ID of the extension whose list of transactions you want to get.
- `id` in `query` (array of string): A transaction ID used to filter the list of transactions. Specify this parameter for each transaction you want to get. For example, `id=1234&id=5678`. You may specify a maximum of 100 IDs.
- `first` in `query` (integer): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100 items per page. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): The list of transactions.
  - `id` (string, required): An ID that identifies the transaction.
  - `timestamp` (string, required): The UTC date and time (in RFC3339 format) of the transaction.
  - `broadcaster_id` (string, required): The ID of the broadcaster that owns the channel where the transaction occurred.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `user_id` (string, required): The ID of the user that purchased the digital product.
  - `user_login` (string, required): The user’s login name.
  - `user_name` (string, required): The user’s display name.
  - `product_type` (string, required): The type of transaction. Possible values are: * BITS_IN_EXTENSION Values: "BITS_IN_EXTENSION"
  - `product_data` (object, required): Contains details about the digital product.
    - `sku` (string, required): An ID that identifies the digital product.
    - `domain` (string, required): Set to `twitch.ext.` \+ `<the extension's ID>`.
    - `cost` (object, required): Contains details about the digital product’s cost.
      - `amount` (integer, required): The amount exchanged for the digital product.
      - `type` (string, required): The type of currency exchanged. Possible values are: * bits Values: "bits"
    - `inDevelopment` (boolean, required): A Boolean value that determines whether the product is in development. Is **true** if the digital product is in development and cannot be exchanged.
    - `displayName` (string, required): The name of the digital product.
    - `expiration` (string, required): This field is always empty since you may purchase only unexpired products.
    - `broadcast` (boolean, required): A Boolean value that determines whether the data was broadcast to all instances of the extension. Is **true** if the data was broadcast to all instances.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s _after_ query parameter.

Error codes: 400, 401, 404

## GET https://api.twitch.tv/helix/extensions/configurations

Gets the specified configuration segment from the specified extension. **Rate Limits**: You may retrieve each segment a maximum of 20 times per minute. __Authorization:__ Requires a signed JSON Web Token (JWT) created by an Extension Backend Service (EBS). For signing requirements, see Signing the JWT. The signed JWT must include the `role`, `user_id`, and `exp` fields (see JWT Schema). The `role` field must be set to _external_.

### Parameters
- `broadcaster_id` in `query` (string): The ID of the broadcaster that installed the extension. This parameter is required if you set the _segment_ parameter to broadcaster or developer. Do not specify this parameter if you set _segment_ to global.
- `extension_id` in `query` (string, required): The ID of the extension that contains the configuration segment you want to get.
- `segment` in `query` (string, required): The type of configuration segment to get. Possible case-sensitive values are: * broadcaster * developer * global You may specify one or more segments. To specify multiple segments, include the `segment` parameter for each segment to get. For example, `segment=broadcaster&segment=developer`. Ignores duplicate segments. Values: "broadcaster", "developer", "global"

### Response 200
- `data` (array of object, required): The list of requested configuration segments. The list is returned in the same order that you specified the list of segments in the request.
  - `segment` (string, required): The type of segment. Possible values are: * broadcaster * developer * global Values: "broadcaster", "developer", "global"
  - `broadcaster_id` (string): The ID of the broadcaster that installed the extension. The object includes this field only if the `segment` query parameter is set to developer or broadcaster.
  - `content` (string, required): The contents of the segment. This string may be a plain-text string or a string-encoded JSON object.
  - `version` (string, required): The version number that identifies this definition of the segment’s data.

Error codes: 400, 401, 429

## PUT https://api.twitch.tv/helix/extensions/configurations

Updates a configuration segment. The segment is limited to 5 KB. Extensions that are active on a channel do not receive the updated configuration. **Rate Limits**: You may update the configuration a maximum of 20 times per minute. __Authorization:__ Requires a signed JSON Web Token (JWT) created by an Extension Backend Service (EBS). For signing requirements, see Signing the JWT. The signed JWT must include the `role`, `user_id`, and `exp` fields (see JWT Schema). The `role` field must be set to _external_.

### Request body
- `extension_id` (string, required): The ID of the extension to update.
- `segment` (string, required): The configuration segment to update. Possible case-sensitive values are: * broadcaster * developer * global Values: "broadcaster", "developer", "global"
- `broadcaster_id` (string): The ID of the broadcaster that installed the extension. Include this field only if the `segment` is set to developer or broadcaster.
- `content` (string): The contents of the segment. This string may be a plain-text string or a string-encoded JSON object.
- `version` (string): The version number that identifies this definition of the segment’s data. If not specified, the latest definition is updated.

### Response 204

Error codes: 400, 401

## PUT https://api.twitch.tv/helix/extensions/required_configuration

Updates the extension’s required_configuration string. Use this endpoint if your extension requires the broadcaster to configure the extension before activating it (to require configuration, you must select **Custom/My Own Service** in Extension Capabilities). For more information, see Required Configurations and Setting Required Configuration. __Authorization:__ Requires a signed JSON Web Token (JWT) created by an EBS. For signing requirements, see Signing the JWT. The signed JWT must include the `role`, `user_id`, and `exp` fields (see JWT Schema). Set the `role` field to _external_ and the `user_id` field to the ID of the user that owns the extension.

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that installed the extension on their channel.

### Request body
- `extension_id` (string, required): The ID of the extension to update.
- `extension_version` (string, required): The version of the extension to update.
- `required_configuration` (string, required): The required_configuration string to use with the extension.

### Response 204

Error codes: 400, 401

## POST https://api.twitch.tv/helix/extensions/pubsub

Sends a message to one or more viewers. You can send messages to a specific channel or to all channels where your extension is active. This endpoint uses the same mechanism as the send JavaScript helper function used to send messages. **Rate Limits**: You may send a maximum of 100 messages per minute per combination of extension client ID and broadcaster ID. __Authorization:__ Requires a signed JSON Web Token (JWT) created by an Extension Backend Service (EBS). For signing requirements, see Signing the JWT. The signed JWT must include the `role`, `user_id`, and `exp` fields (see JWT Schema) along with the `channel_id` and `pubsub_perms` fields. The `role` field must be set to _external_. To send the message to a specific channel, set the `channel_id` field in the JWT to the channel’s ID and set the `pubsub_perms.send` array to _broadcast_. ``` { "exp": 1503343947, "user_id": "27419011", "role": "external", "channel_id": "27419011", "pubsub_perms": { "send":[ "broadcast" ] } } ``` To send the message to all channels on which your extension is active, set the `channel_id` field to _all_ and set the `pubsub_perms.send` array to _global_. ``` { "exp": 1503343947, "user_id": "27419011", "role": "external", "channel_id": "all", "pubsub_perms": { "send":[ "global" ] } } ```

### Request body
- `target` (array of string, required): The target of the message. Possible values are: * broadcast * global * whisper-<user-id> If `is_global_broadcast` is **true**, you must set this field to global. The broadcast and global values are mutually exclusive; specify only one of them.
- `broadcaster_id` (string, required): The ID of the broadcaster to send the message to. Don’t include this field if `is_global_broadcast` is set to **true**.
- `is_global_broadcast` (boolean): A Boolean value that determines whether the message should be sent to all channels where your extension is active. Set to **true** if the message should be sent to all channels. The default is **false**.
- `message` (string, required): The message to send. The message can be a plain-text string or a string-encoded JSON object. The message is limited to a maximum of 5 KB.

### Response 204

Error codes: 400, 401, 403, 422

## GET https://api.twitch.tv/helix/extensions/live

Gets a list of broadcasters that are streaming live and have installed or activated the extension. It may take a few minutes for the list to include or remove broadcasters that have recently gone live or stopped broadcasting. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `extension_id` in `query` (string, required): The ID of the extension to get. Returns the list of broadcasters that are live and that have installed or activated this extension.
- `first` in `query` (integer): The specific maximum number of items per page in the response. The actual number returned may be less than this limit. Read More
- `after` in `query` (string): The cursor used to get the next page of results. The `pagination` field in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): The list of broadcasters that are streaming live and that have installed or activated the extension.
  - `broadcaster_id` (string, required): The ID of the broadcaster that is streaming live and has installed or activated the extension.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `game_name` (string, required): The name of the category or game being streamed.
  - `game_id` (string, required): The ID of the category or game being streamed.
  - `title` (string, required): The title of the broadcaster’s stream. May be an empty string if not specified.
- `pagination` (string): This field contains the cursor used to page through the results. The field is empty if there are no more pages left to page through. Note that this field is a string compared to other endpoints that use a **Pagination** object. Read More

Error codes: 400, 401, 404

## GET https://api.twitch.tv/helix/extensions/jwt/secrets

Gets an extension’s list of shared secrets. __Authorization:__ Requires a signed JSON Web Token (JWT) created by an Extension Backend Service (EBS). For signing requirements, see Signing the JWT. The signed JWT must include the `role`, `user_id`, and `exp` fields (see JWT Schema). The `role` field must be set to _external_.

### Response 200
- `data` (array of object, required): The list of shared secrets that the extension created.
  - `format_version` (integer, required): The version number that identifies this definition of the secret’s data.
  - `secrets` (array of object, required): The list of secrets.
    - `content` (string, required): The raw secret that you use with JWT encoding.
    - `active_at` (string, required): The UTC date and time (in RFC3339 format) that you may begin using this secret to sign a JWT.
    - `expires_at` (string, required): The UTC date and time (in RFC3339 format) that you must stop using this secret to decode a JWT.

Error codes: 400, 401

## POST https://api.twitch.tv/helix/extensions/jwt/secrets

Creates a shared secret used to sign and verify JWT tokens. Creating a new secret removes the current secrets from service. Use this function only when you are ready to use the new secret it returns. __Authorization:__ Requires a signed JSON Web Token (JWT) created by an Extension Backend Service (EBS). For signing requirements, see Signing the JWT. The signed JWT must include the `role`, `user_id`, and `exp` fields (see JWT Schema). The `role` field must be set to _external_.

### Parameters
- `extension_id` in `query` (string, required): The ID of the extension to apply the shared secret to.
- `delay` in `query` (integer): The amount of time, in seconds, to delay activating the secret. The delay should provide enough time for instances of the extension to gracefully switch over to the new secret. The minimum delay is 300 seconds (5 minutes). The default is 300 seconds.

### Response 200
- `data` (array of object, required): A list that contains the newly added secrets.
  - `format_version` (integer, required): The version number that identifies this definition of the secret’s data.
  - `secrets` (array of object, required): The list of secrets.
    - `content` (string, required): The raw secret that you use with JWT encoding.
    - `active_at` (string, required): The UTC date and time (in RFC3339 format) that you may begin using this secret to sign a JWT.
    - `expires_at` (string, required): The UTC date and time (in RFC3339 format) that you must stop using this secret to decode a JWT.

Error codes: 400, 401

## POST https://api.twitch.tv/helix/extensions/chat

Sends a message to the specified broadcaster’s chat room. The extension’s name is used as the username for the message in the chat room. To send a chat message, your extension must enable **Chat Capabilities** (under your extension’s **Capabilities** tab). **Rate Limits**: You may send a maximum of 12 messages per minute per channel. __Authorization:__ Requires a signed JSON Web Token (JWT) created by an Extension Backend Service (EBS). For signing requirements, see Signing the JWT. The signed JWT must include the `role` and `user_id` fields (see JWT Schema). The `role` field must be set to _external_.

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that has activated the extension.

### Request body
- `text` (string, required): The message. The message may contain a maximum of 280 characters.
- `extension_id` (string, required): The ID of the extension that’s sending the chat message.
- `extension_version` (string, required): The extension’s version number.

### Response 204

Error codes: 400, 401

## GET https://api.twitch.tv/helix/extensions

Gets information about an extension. __Authorization:__ Requires a signed JSON Web Token (JWT) created by an Extension Backend Service (EBS). For signing requirements, see Signing the JWT. The signed JWT must include the `role` field (see JWT Schema), and the `role` field must be set to _external_.

### Parameters
- `extension_id` in `query` (string, required): The ID of the extension to get.
- `extension_version` in `query` (string): The version of the extension to get. If not specified, it returns the latest, released version. If you don’t have a released version, you must specify a version; otherwise, the list is empty.

### Response 200
- `data` (array of object, required): A list that contains the specified extension.
  - `author_name` (string, required): The name of the user or organization that owns the extension.
  - `bits_enabled` (boolean, required): A Boolean value that determines whether the extension has features that use Bits. Is **true** if the extension has features that use Bits.
  - `can_install` (boolean, required): A Boolean value that determines whether a user can install the extension on their channel. Is **true** if a user can install the extension. Typically, this is set to **false** if the extension is currently in testing mode and requires users to be allowlisted (the allowlist is configured on Twitch’s developer site under the **Extensions** \-> **Extension** \-> **Version** \-> **Access**).
  - `configuration_location` (string, required): The location of where the extension’s configuration is stored. Possible values are: * hosted — The Extensions Configuration Service hosts the configuration. * custom — The Extension Backend Service (EBS) hosts the configuration. * none — The extension doesn't require configuration. Values: "hosted", "custom", "none"
  - `description` (string, required): A longer description of the extension. It appears on the details page.
  - `eula_tos_url` (string, required): A URL to the extension’s Terms of Service.
  - `has_chat_support` (boolean, required): A Boolean value that determines whether the extension can communicate with the installed channel’s chat. Is **true** if the extension can communicate with the channel’s chat room.
  - `icon_url` (string, required): A URL to the default icon that’s displayed in the Extensions directory.
  - `icon_urls` (object, required): A dictionary that contains URLs to different sizes of the default icon. The dictionary’s key identifies the icon’s size (for example, 24x24), and the dictionary’s value contains the URL to the icon.
    - `100x100` (string): 
    - `24x24` (string): 
    - `300x200` (string): 
  - `id` (string, required): The extension’s ID.
  - `name` (string, required): The extension’s name.
  - `privacy_policy_url` (string, required): A URL to the extension’s privacy policy.
  - `request_identity_link` (boolean, required): A Boolean value that determines whether the extension wants to explicitly ask viewers to link their Twitch identity.
  - `screenshot_urls` (array of string, required): A list of URLs to screenshots that are shown in the Extensions marketplace.
  - `state` (string, required): The extension’s state. Possible values are: * Approved * AssetsUploaded * Deleted * Deprecated * InReview * InTest * PendingAction * Rejected * Released Values: "Approved", "AssetsUploaded", "Deleted", "Deprecated", "InReview", "InTest", "PendingAction", "Rejected", "Released"
  - `subscriptions_support_level` (string, required): Indicates whether the extension can view the user’s subscription level on the channel that the extension is installed on. Possible values are: * none — The extension can't view the user’s subscription level. * optional — The extension can view the user’s subscription level. Values: "none", "optional"
  - `summary` (string, required): A short description of the extension that streamers see when hovering over the discovery splash screen in the Extensions manager.
  - `support_email` (string, required): The email address that users use to get support for the extension.
  - `version` (string, required): The extension’s version number.
  - `viewer_summary` (string, required): A brief description displayed on the channel to explain how the extension works.
  - `views` (object, required): Describes all views-related information such as how the extension is displayed on mobile devices.
    - `mobile` (object, required): Describes how the extension is displayed on mobile devices.
      - `viewer_url` (string, required): The HTML file that is shown to viewers on mobile devices. This page is presented to viewers as a panel behind the chat area of the mobile app.
    - `panel` (object, required): Describes how the extension is rendered if the extension may be activated as a panel extension.
      - `viewer_url` (string, required): The HTML file that is shown to viewers on the channel page when the extension is activated in a Panel slot.
      - `height` (integer, required): The height, in pixels, of the panel component that the extension is rendered in.
      - `can_link_external_content` (boolean, required): A Boolean value that determines whether the extension can link to non-Twitch domains.
    - `video_overlay` (object, required): Describes how the extension is rendered if the extension may be activated as a video-overlay extension.
      - `viewer_url` (string, required): The HTML file that is shown to viewers on the channel page when the extension is activated on the Video - Overlay slot.
      - `can_link_external_content` (boolean, required): A Boolean value that determines whether the extension can link to non-Twitch domains.
    - `component` (object, required): Describes how the extension is rendered if the extension may be activated as a video-component extension.
      - `viewer_url` (string, required): The HTML file that is shown to viewers on the channel page when the extension is activated in a Video - Component slot.
      - `aspect_ratio_x` (integer, required): The width value of the ratio (width : height) which determines the extension’s width, and how the extension’s iframe will resize in different video player environments.
      - `aspect_ratio_y` (integer, required): The height value of the ratio (width : height) which determines the extension’s height, and how the extension’s iframe will resize in different video player environments.
      - `autoscale` (boolean, required): A Boolean value that determines whether to apply CSS zoom. If **true**, a CSS zoom is applied such that the size of the extension is variable but the inner dimensions are fixed based on Scale Pixels. This allows your extension to render as if it is of fixed width and height. If **false**, the inner dimensions of the extension iframe are variable, meaning your extension must implement responsiveness.
      - `scale_pixels` (integer, required): The base width, in pixels, of the extension to use when scaling (see `autoscale`). This value is ignored if `autoscale` is **false**.
      - `target_height` (integer, required): The height as a percent of the maximum height of a video component extension. Values are between 1% - 100%.
      - `can_link_external_content` (boolean, required): A Boolean value that determines whether the extension can link to non-Twitch domains.
    - `config` (object, required): Describes the view that is shown to broadcasters while they are configuring your extension within the Extension Manager.
      - `viewer_url` (string, required): The HTML file shown to broadcasters while they are configuring your extension within the Extension Manager.
      - `can_link_external_content` (boolean, required): A Boolean value that determines whether the extension can link to non-Twitch domains.
  - `allowlisted_config_urls` (array of string, required): Allowlisted configuration URLs for displaying the extension (the allowlist is configured on Twitch’s developer site under the **Extensions** \-> **Extension** \-> **Version** \-> **Capabilities**).
  - `allowlisted_panel_urls` (array of string, required): Allowlisted panel URLs for displaying the extension (the allowlist is configured on Twitch’s developer site under the **Extensions** \-> **Extension** \-> **Version** \-> **Capabilities**).

Error codes: 400, 401, 404

## GET https://api.twitch.tv/helix/extensions/released

Gets information about a released extension. Returns the extension if its `state` is Released. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `extension_id` in `query` (string, required): The ID of the extension to get.
- `extension_version` in `query` (string): The version of the extension to get. If not specified, it returns the latest version.

### Response 200
- `data` (array of object, required): A list that contains the specified extension.
  - `author_name` (string, required): The name of the user or organization that owns the extension.
  - `bits_enabled` (boolean, required): A Boolean value that determines whether the extension has features that use Bits. Is **true** if the extension has features that use Bits.
  - `can_install` (boolean, required): A Boolean value that determines whether a user can install the extension on their channel. Is **true** if a user can install the extension. Typically, this is set to **false** if the extension is currently in testing mode and requires users to be allowlisted (the allowlist is configured on Twitch’s developer site under the **Extensions** \-> **Extension** \-> **Version** \-> **Access**).
  - `configuration_location` (string, required): The location of where the extension’s configuration is stored. Possible values are: * hosted — The Extensions Configuration Service hosts the configuration. * custom — The Extension Backend Service (EBS) hosts the configuration. * none — The extension doesn't require configuration. Values: "hosted", "custom", "none"
  - `description` (string, required): A longer description of the extension. It appears on the details page.
  - `eula_tos_url` (string, required): A URL to the extension’s Terms of Service.
  - `has_chat_support` (boolean, required): A Boolean value that determines whether the extension can communicate with the installed channel’s chat. Is **true** if the extension can communicate with the channel’s chat room.
  - `icon_url` (string, required): A URL to the default icon that’s displayed in the Extensions directory.
  - `icon_urls` (object, required): A dictionary that contains URLs to different sizes of the default icon. The dictionary’s key identifies the icon’s size (for example, 24x24), and the dictionary’s value contains the URL to the icon.
    - `100x100` (string): 
    - `24x24` (string): 
    - `300x200` (string): 
  - `id` (string, required): The extension’s ID.
  - `name` (string, required): The extension’s name.
  - `privacy_policy_url` (string, required): A URL to the extension’s privacy policy.
  - `request_identity_link` (boolean, required): A Boolean value that determines whether the extension wants to explicitly ask viewers to link their Twitch identity.
  - `screenshot_urls` (array of string, required): A list of URLs to screenshots that are shown in the Extensions marketplace.
  - `state` (string, required): The extension’s state. Possible values are: * Approved * AssetsUploaded * Deleted * Deprecated * InReview * InTest * PendingAction * Rejected * Released Values: "Approved", "AssetsUploaded", "Deleted", "Deprecated", "InReview", "InTest", "PendingAction", "Rejected", "Released"
  - `subscriptions_support_level` (string, required): Indicates whether the extension can view the user’s subscription level on the channel that the extension is installed on. Possible values are: * none — The extension can't view the user’s subscription level. * optional — The extension can view the user’s subscription level. Values: "none", "optional"
  - `summary` (string, required): A short description of the extension that streamers see when hovering over the discovery splash screen in the Extensions manager.
  - `support_email` (string, required): The email address that users use to get support for the extension.
  - `version` (string, required): The extension’s version number.
  - `viewer_summary` (string, required): A brief description displayed on the channel to explain how the extension works.
  - `views` (object, required): Describes all views-related information such as how the extension is displayed on mobile devices.
    - `mobile` (object, required): Describes how the extension is displayed on mobile devices.
      - `viewer_url` (string, required): The HTML file that is shown to viewers on mobile devices. This page is presented to viewers as a panel behind the chat area of the mobile app.
    - `panel` (object, required): Describes how the extension is rendered if the extension may be activated as a panel extension.
      - `viewer_url` (string, required): The HTML file that is shown to viewers on the channel page when the extension is activated in a Panel slot.
      - `height` (integer, required): The height, in pixels, of the panel component that the extension is rendered in.
      - `can_link_external_content` (boolean, required): A Boolean value that determines whether the extension can link to non-Twitch domains.
    - `video_overlay` (object, required): Describes how the extension is rendered if the extension may be activated as a video-overlay extension.
      - `viewer_url` (string, required): The HTML file that is shown to viewers on the channel page when the extension is activated on the Video - Overlay slot.
      - `can_link_external_content` (boolean, required): A Boolean value that determines whether the extension can link to non-Twitch domains.
    - `component` (object, required): Describes how the extension is rendered if the extension may be activated as a video-component extension.
      - `viewer_url` (string, required): The HTML file that is shown to viewers on the channel page when the extension is activated in a Video - Component slot.
      - `aspect_ratio_x` (integer, required): The width value of the ratio (width : height) which determines the extension’s width, and how the extension’s iframe will resize in different video player environments.
      - `aspect_ratio_y` (integer, required): The height value of the ratio (width : height) which determines the extension’s height, and how the extension’s iframe will resize in different video player environments.
      - `autoscale` (boolean, required): A Boolean value that determines whether to apply CSS zoom. If **true**, a CSS zoom is applied such that the size of the extension is variable but the inner dimensions are fixed based on Scale Pixels. This allows your extension to render as if it is of fixed width and height. If **false**, the inner dimensions of the extension iframe are variable, meaning your extension must implement responsiveness.
      - `scale_pixels` (integer, required): The base width, in pixels, of the extension to use when scaling (see `autoscale`). This value is ignored if `autoscale` is **false**.
      - `target_height` (integer, required): The height as a percent of the maximum height of a video component extension. Values are between 1% - 100%.
      - `can_link_external_content` (boolean, required): A Boolean value that determines whether the extension can link to non-Twitch domains.
    - `config` (object, required): Describes the view that is shown to broadcasters while they are configuring your extension within the Extension Manager.
      - `viewer_url` (string, required): The HTML file shown to broadcasters while they are configuring your extension within the Extension Manager.
      - `can_link_external_content` (boolean, required): A Boolean value that determines whether the extension can link to non-Twitch domains.
  - `allowlisted_config_urls` (array of string, required): Allowlisted configuration URLs for displaying the extension (the allowlist is configured on Twitch’s developer site under the **Extensions** \-> **Extension** \-> **Version** \-> **Capabilities**).
  - `allowlisted_panel_urls` (array of string, required): Allowlisted panel URLs for displaying the extension (the allowlist is configured on Twitch’s developer site under the **Extensions** \-> **Extension** \-> **Version** \-> **Capabilities**).

Error codes: 400, 401, 404
