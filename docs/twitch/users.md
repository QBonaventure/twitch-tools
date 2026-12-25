## GET https://api.twitch.tv/helix/users

Gets information about one or more users. You may look up users using their user ID, login name, or both but the sum total of the number of users you may look up is 100\. For example, you may specify 50 IDs and 50 names or 100 IDs or names, but you cannot specify 100 IDs and 100 names. If you don’t specify IDs or login names, the request returns information about the user in the access token if you specify a user access token. To include the user’s verified email address in the response, you must use a user access token that includes the **user:read:email** scope. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `id` in `query` (array of string): The ID of the user to get. To specify more than one user, include the _id_ parameter for each user to get. For example, `id=1234&id=5678`. The maximum number of IDs you may specify is 100.
- `login` in `query` (array of string): The login name of the user to get. To specify more than one user, include the _login_ parameter for each user to get. For example, `login=foo&login=bar`. The maximum number of login names you may specify is 100.

### Response 200
- `data` (array of object, required): The list of users.
  - `id` (string, required): An ID that identifies the user.
  - `login` (string, required): The user's login name.
  - `display_name` (string, required): The user's display name.
  - `type` (string, required): The type of user. Possible values are: * admin — Twitch administrator * global_mod * staff — Twitch staff * "" — Normal user Values: "admin", "global_mod", "staff", ""
  - `broadcaster_type` (string, required): The type of broadcaster. Possible values are: * affiliate — An affiliate broadcaster * partner — A partner broadcaster * "" — A normal broadcaster Values: "affiliate", "partner", ""
  - `description` (string, required): The user's description of their channel.
  - `profile_image_url` (string, required): A URL to the user's profile image.
  - `offline_image_url` (string, required): A URL to the user's offline image.
  - `view_count` (integer, required): The number of times the user's channel has been viewed. **NOTE**: This field has been deprecated (see Get Users API endpoint – "view_count" deprecation). Any data in this field is not valid and should not be used.
  - `email` (string): The user's verified email address. The object includes this field only if the user access token includes the **user:read:email** scope. If the request contains more than one user, only the user associated with the access token that provided consent will include an email address — the email address for all other users will be empty.
  - `created_at` (string, required): The UTC date and time that the user's account was created. The timestamp is in RFC3339 format.

Error codes: 400, 401

## PUT https://api.twitch.tv/helix/users

Updates the specified user’s information. The user ID in the OAuth token identifies the user whose information you want to update. To include the user’s verified email address in the response, the user access token must also include the **user:read:email** scope. __Authorization:__ Requires a user access token that includes the **user:edit** scope.

Scopes listed: user:edit

### Parameters
- `description` in `query` (string): The string to update the channel’s description to. The description is limited to a maximum of 300 characters. To remove the description, specify this parameter but don’t set it’s value (for example, `?description=`).

### Response 200
- `data` (array of object, required): A list contains the single user that you updated.
  - `id` (string, required): An ID that identifies the user.
  - `login` (string, required): The user's login name.
  - `display_name` (string, required): The user's display name.
  - `type` (string, required): The type of user. Possible values are: * admin — Twitch administrator * global_mod * staff — Twitch staff * "" — Normal user Values: "admin", "global_mod", "staff", ""
  - `broadcaster_type` (string, required): The type of broadcaster. Possible values are: * affiliate — An affiliate broadcaster * partner — A partner broadcaster * "" — A normal broadcaster Values: "affiliate", "partner", ""
  - `description` (string, required): The user's description of their channel.
  - `profile_image_url` (string, required): A URL to the user's profile image.
  - `offline_image_url` (string, required): A URL to the user's offline image.
  - `view_count` (integer, required): The number of times the user's channel has been viewed. **NOTE**: This field has been deprecated (see Get Users API endpoint – "view_count" deprecation). Any data in this field is not valid and should not be used.
  - `email` (string): The user's verified email address. The object includes this field only if the user access token includes the **user:read:email** scope. If the request contains more than one user, only the user associated with the access token that provided consent will include an email address — the email address for all other users will be empty.
  - `created_at` (string, required): The UTC date and time that the user's account was created. The timestamp is in RFC3339 format.

Error codes: 400, 401, 429

## GET https://api.twitch.tv/helix/users/blocks

Gets the list of users that the broadcaster has blocked. Read More __Authorization:__ Requires a user access token that includes the **user:read:blocked_users** scope.

Scopes listed: user:read:blocked_users

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose list of blocked users you want to get.
- `first` in `query` (integer): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100\. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): The list of blocked users. The list is in descending order by when the user was blocked.
  - `user_id` (string, required): An ID that identifies the blocked user.
  - `user_login` (string, required): The blocked user’s login name.
  - `display_name` (string, required): The blocked user’s display name.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through.Read More
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s _after_ query parameter.

Error codes: 400, 401

## PUT https://api.twitch.tv/helix/users/blocks

Blocks the specified user from interacting with or having contact with the broadcaster. The user ID in the OAuth token identifies the broadcaster who is blocking the user. To learn more about blocking users, see Block Other Users on Twitch. __Authorization:__ Requires a user access token that includes the **user:manage:blocked_users** scope.

Scopes listed: user:manage:blocked_users

### Parameters
- `target_user_id` in `query` (string, required): The ID of the user to block. The API ignores the request if the broadcaster has already blocked the user.
- `source_context` in `query` (string): The location where the harassment took place that is causing the brodcaster to block the user. Possible values are: * chat * whisper . Values: "chat", "whisper"
- `reason` in `query` (string): The reason that the broadcaster is blocking the user. Possible values are: * harassment * spam * other Values: "harassment", "spam", "other"

### Response 204

Error codes: 400, 401

## DELETE https://api.twitch.tv/helix/users/blocks

Removes the user from the broadcaster’s list of blocked users. The user ID in the OAuth token identifies the broadcaster who’s removing the block. __Authorization:__ Requires a user access token that includes the **user:manage:blocked_users** scope.

Scopes listed: user:manage:blocked_users

### Parameters
- `target_user_id` in `query` (string, required): The ID of the user to remove from the broadcaster’s list of blocked users. The API ignores the request if the broadcaster hasn’t blocked the user.

### Response 204

Error codes: 400, 401

## GET https://api.twitch.tv/helix/users/extensions/list

Gets a list of all extensions (both active and inactive) that the broadcaster has installed. The user ID in the access token identifies the broadcaster. __Authorization:__ Requires a user access token that includes the **user:read:broadcast** or **user:edit:broadcast** scope. To include inactive extensions, you must include the **user:edit:broadcast** scope.

Scopes listed: user:edit:broadcast, user:read:broadcast

### Response 200
- `data` (array of object, required): The list of extensions that the user has installed.
  - `id` (string, required): An ID that identifies the extension.
  - `version` (string, required): The extension's version.
  - `name` (string, required): The extension's name.
  - `can_activate` (boolean, required): A Boolean value that determines whether the extension is configured and can be activated. Is **true** if the extension is configured and can be activated.
  - `type` (array of string, required): The extension types that you can activate for this extension. Possible values are: * component * mobile * overlay * panel

Error codes: 401

## GET https://api.twitch.tv/helix/users/extensions

Gets the active extensions that the broadcaster has installed for each configuration. NOTE: To include extensions that you have under development, you must specify a user access token that includes the **user:read:broadcast** or **user:edit:broadcast** scope. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `user_id` in `query` (string): The ID of the broadcaster whose active extensions you want to get. This parameter is required if you specify an app access token and is optional if you specify a user access token. If you specify a user access token and don’t specify this parameter, the API uses the user ID from the access token.

### Response 200
- `data` (object): The active extensions that the broadcaster has installed.
  - `panel` (object): A dictionary that contains the data for a panel extension. The dictionary’s key is a sequential number beginning with 1\. The following fields contain the panel’s data for each key.
    - `<key>` (object): 
      - `active` (boolean, required): A Boolean value that determines the extension’s activation state. If **false**, the user has not configured a panel extension.
      - `id` (string): An ID that identifies the extension.
      - `version` (string): The extension’s version.
      - `name` (string): The extension’s name.
  - `overlay` (object): A dictionary that contains the data for a video-overlay extension. The dictionary’s key is a sequential number beginning with 1\. The following fields contain the overlay’s data for each key.
    - `<key>` (object): 
      - `active` (boolean, required): A Boolean value that determines the extension’s activation state. If **false**, the user has not configured an overlay extension.
      - `id` (string): An ID that identifies the extension.
      - `version` (string): The extension’s version.
      - `name` (string): The extension’s name.
  - `component` (object): A dictionary that contains the data for a video-component extension. The dictionary’s key is a sequential number beginning with 1\. The following fields contain the component’s data for each key.
    - `<key>` (object): 
      - `active` (boolean, required): A Boolean value that determines the extension’s activation state. If **false**, the user has not configured a component extension.
      - `id` (string): An ID that identifies the extension.
      - `version` (string): The extension’s version.
      - `name` (string): The extension’s name.
      - `x` (integer): The x-coordinate where the extension is placed.
      - `y` (integer): The y-coordinate where the extension is placed.

Error codes: 400, 401

## PUT https://api.twitch.tv/helix/users/extensions

Updates an installed extension’s information. You can update the extension’s activation state, ID, and version number. The user ID in the access token identifies the broadcaster whose extensions you’re updating. NOTE: If you try to activate an extension under multiple extension types, the last write wins (and there is no guarantee of write order). __Authorization:__ Requires a user access token that includes the **user:edit:broadcast** scope.

Scopes listed: user:edit:broadcast

### Request body
- `data` (object, required): The extensions to update. The `data` field is a dictionary of extension types. The dictionary’s possible keys are: panel, overlay, or component. The key’s value is a dictionary of extensions. For the extension’s dictionary, the key is a sequential number beginning with 1\. For panel and overlay extensions, the key’s value is an object that contains the following fields: `active` (true/false), `id` (the extension’s ID), and `version` (the extension’s version). For component extensions, the key’s value includes the above fields plus the `x` and `y` fields, which identify the coordinate where the extension is placed.
  - `panel` (object): 
    - `<key>` (object): 
      - `active` (boolean, required): A Boolean value that determines the extension’s activation state. If **false**, the user has not configured a panel extension.
      - `id` (string): An ID that identifies the extension.
      - `version` (string): The extension’s version.
  - `overlay` (object): 
    - `<key>` (object): 
      - `active` (boolean, required): A Boolean value that determines the extension’s activation state. If **false**, the user has not configured an overlay extension.
      - `id` (string): An ID that identifies the extension.
      - `version` (string): The extension’s version.
  - `component` (object): 
    - `<key>` (object): 
      - `active` (boolean, required): A Boolean value that determines the extension’s activation state. If **false**, the user has not configured a component extension.
      - `id` (string): An ID that identifies the extension.
      - `version` (string): The extension’s version.
      - `x` (integer): The x-coordinate where the extension is placed.
      - `y` (integer): The y-coordinate where the extension is placed.

### Response 200
- `data` (object, required): The extensions that the broadcaster updated.
  - `panel` (object, required): A dictionary that contains the data for a panel extension. The dictionary’s key is a sequential number beginning with 1\. The following fields contain the panel’s data for each key.
    - `<key>` (object): 
      - `active` (boolean, required): A Boolean value that determines the extension’s activation state. If **false**, the user has not configured a panel extension.
      - `id` (string): An ID that identifies the extension.
      - `version` (string): The extension’s version.
      - `name` (string): The extension’s name.
  - `overlay` (object, required): A dictionary that contains the data for a video-overlay extension. The dictionary’s key is a sequential number beginning with 1\. The following fields contain the overlay’s data for each key.
    - `<key>` (object): 
      - `active` (boolean, required): A Boolean value that determines the extension’s activation state. If **false**, the user has not configured an overlay extension.
      - `id` (string): An ID that identifies the extension.
      - `version` (string): The extension’s version.
      - `name` (string): The extension’s name.
  - `component` (object, required): A dictionary that contains the data for a video-component extension. The dictionary’s key is a sequential number beginning with 1\. The following fields contain the component’s data for each key.
    - `<key>` (object): 
      - `active` (boolean, required): A Boolean value that determines the extension’s activation state. If **false**, the user has not configured a component extension.
      - `id` (string): An ID that identifies the extension.
      - `version` (string): The extension’s version.
      - `name` (string): The extension’s name.
      - `x` (integer): The x-coordinate where the extension is placed.
      - `y` (integer): The y-coordinate where the extension is placed.

Error codes: 400, 401, 404
