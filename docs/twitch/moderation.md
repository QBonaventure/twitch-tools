## POST https://api.twitch.tv/helix/moderation/enforcements/status

Checks whether AutoMod would flag the specified message for review. AutoMod is a moderation tool that holds inappropriate or harassing chat messages for moderators to review. Moderators approve or deny the messages that AutoMod flags; only approved messages are released to chat. AutoMod detects misspellings and evasive language automatically. For information about AutoMod, see How to Use AutoMod. **Rate Limits**: Rates are limited per channel based on the account type rather than per access token. | Account type | Limit per minute | Limit per hour | | - | - | - | | Normal | 5 | 50 | | Affiliate | 10 | 100 | | Partner | 30 | 300 | The above limits are in addition to the standard Twitch API rate limits. The rate limit headers in the response represent the Twitch rate limits and not the above limits. __Authorization:__ Requires one of the following: * A user access token that includes the **moderation:read** scope. * An app access token where the application, through a prior authorization, has the **moderation:read** scope for the user represented by the `broadcaster_id` query parameter.

Scopes listed: moderation:read

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose AutoMod settings and list of blocked terms are used to check the message. This ID must match the user ID in the access token.

### Request body
- `data` (array of object, required): The list of messages to check. The list must contain at least one message and may contain up to a maximum of 100 messages.
  - `msg_id` (string, required): A caller-defined ID used to correlate this message with the same message in the response.
  - `msg_text` (string, required): The message to check.

### Response 200
- `data` (array of object, required): The list of messages and whether Twitch would approve them for chat.
  - `msg_id` (string, required): The caller-defined ID passed in the request.
  - `is_permitted` (boolean, required): A Boolean value that indicates whether Twitch would approve the message for chat or hold it for moderator review or block it from chat. Is **true** if Twitch would approve the message; otherwise, **false** if Twitch would hold the message for moderator review or block it from chat.

Error codes: 400, 401, 403, 429

## POST https://api.twitch.tv/helix/moderation/automod/message

Allow or deny the message that AutoMod flagged for review. For information about AutoMod, see How to Use AutoMod. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:manage:automod** scope. * An app access token where the application, through a prior authorization, has the **moderator:manage:automod** scope for the user represented by the `user_id` query parameter.

Scopes listed: moderator:manage:automod

### Request body
- `user_id` (string, required): The moderator who is approving or denying the held message. This ID must match the user ID in the access token.
- `msg_id` (string, required): The ID of the message to allow or deny.
- `action` (string, required): The action to take for the message. Possible values are: * ALLOW * DENY Values: "ALLOW", "DENY"

### Response 204

Error codes: 400, 401, 403, 404

## GET https://api.twitch.tv/helix/moderation/automod/settings

Gets the broadcaster’s AutoMod settings. The settings are used to automatically block inappropriate or harassing messages from appearing in the broadcaster’s chat room. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:read:automod_settings** or **moderator:manage:automod_settings** scope. * An app access token where the application, through a prior authorization, has the **moderator:read:automod_settings** or **moderator:manage:automod_settings** scope for the user represented by the `moderator_id` query parameter.

Scopes listed: moderator:manage:automod_settings, moderator:read:automod_settings

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose AutoMod settings you want to get.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the user ID in the user access token.

### Response 200
- `data` (array of object, required): The list of AutoMod settings. The list contains a single object that contains all the AutoMod settings.
  - `broadcaster_id` (string, required): The broadcaster’s ID.
  - `moderator_id` (string, required): The moderator’s ID.
  - `overall_level` (integer, required): The default AutoMod level for the broadcaster. This field is **null** if the broadcaster has set one or more of the individual settings.
  - `disability` (integer, required): The Automod level for discrimination against disability.
  - `aggression` (integer, required): The Automod level for hostility involving aggression.
  - `sexuality_sex_or_gender` (integer, required): The AutoMod level for discrimination based on sexuality, sex, or gender.
  - `misogyny` (integer, required): The Automod level for discrimination against women.
  - `bullying` (integer, required): The Automod level for hostility involving name calling or insults.
  - `swearing` (integer, required): The Automod level for profanity.
  - `race_ethnicity_or_religion` (integer, required): The Automod level for racial discrimination.
  - `sex_based_terms` (integer, required): The Automod level for sexual content.

Error codes: 400, 401, 403

## PUT https://api.twitch.tv/helix/moderation/automod/settings

Updates the broadcaster’s AutoMod settings. The settings are used to automatically block inappropriate or harassing messages from appearing in the broadcaster’s chat room. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:manage:automod_settings** scope. * An app access token where the application, through a prior authorization, has the **moderator:manage:automod_settings** scope for the user represented by the `moderator_id` query parameter. __Request Body:__ Because PUT is an overwrite operation, you must include all the fields that you want set after the operation completes. Typically, you’ll send a GET request, update the fields you want to change, and pass that object in the PUT request. You may set either `overall_level` or the individual settings like `aggression`, but not both. Setting `overall_level` applies default values to the individual settings. However, setting `overall_level` to 4 does not necessarily mean that it applies 4 to all the individual settings. Instead, it applies a set of recommended defaults to the rest of the settings. For example, if you set `overall_level` to 2, Twitch provides some filtering on discrimination and sexual content, but more filtering on hostility (see the first example response). If `overall_level` is currently set and you update `swearing` to 3, `overall_level` will be set to **null** and all settings other than `swearing` will be set to 0\. The same is true if individual settings are set and you update `overall_level` to 3 — all the individual settings are updated to reflect the default level. Note that if you set all the individual settings to values that match what `overall_level` would have set them to, Twitch changes AutoMod to use the default AutoMod level instead of using the individual settings. Valid values for all levels are from 0 (no filtering) through 4 (most aggressive filtering). These levels affect how aggressively AutoMod holds back messages for moderators to review before they appear in chat or are denied (not shown).

Scopes listed: moderator:manage:automod_settings

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose AutoMod settings you want to update.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the user ID in the user access token.

### Request body
- `aggression` (integer): The Automod level for hostility involving aggression.
- `bullying` (integer): The Automod level for hostility involving name calling or insults.
- `disability` (integer): The Automod level for discrimination against disability.
- `misogyny` (integer): The Automod level for discrimination against women.
- `overall_level` (integer): The default AutoMod level for the broadcaster.
- `race_ethnicity_or_religion` (integer): The Automod level for racial discrimination.
- `sex_based_terms` (integer): The Automod level for sexual content.
- `sexuality_sex_or_gender` (integer): The AutoMod level for discrimination based on sexuality, sex, or gender.
- `swearing` (integer): The Automod level for profanity.

### Response 200
- `data` (array of object, required): The list of AutoMod settings. The list contains a single object that contains all the AutoMod settings.
  - `broadcaster_id` (string, required): The broadcaster’s ID.
  - `moderator_id` (string, required): The moderator’s ID.
  - `overall_level` (integer, required): The default AutoMod level for the broadcaster. This field is **null** if the broadcaster has set one or more of the individual settings.
  - `disability` (integer, required): The Automod level for discrimination against disability.
  - `aggression` (integer, required): The Automod level for hostility involving aggression.
  - `sexuality_sex_or_gender` (integer, required): The AutoMod level for discrimination based on sexuality, sex, or gender.
  - `misogyny` (integer, required): The Automod level for discrimination against women.
  - `bullying` (integer, required): The Automod level for hostility involving name calling or insults.
  - `swearing` (integer, required): The Automod level for profanity.
  - `race_ethnicity_or_religion` (integer, required): The Automod level for racial discrimination.
  - `sex_based_terms` (integer, required): The Automod level for sexual content.

Error codes: 400, 401, 403

## GET https://api.twitch.tv/helix/moderation/banned

Gets all users that the broadcaster banned or put in a timeout. __Authorization:__ Requires one of the following: * A user access token that includes the **moderation:read** or **moderator:manage:banned_users** scope. * An app access token where the application, through a prior authorization, has the **moderation:read** or **moderator:manage:banned_users** scope for the user represented by the `broadcaster_id` query parameter.

Scopes listed: moderation:read, moderator:manage:banned_users

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose list of banned users you want to get. This ID must match the user ID in the access token.
- `user_id` in `query` (array of string): A list of user IDs used to filter the results. To specify more than one ID, include this parameter for each user you want to get. For example, `user_id=1234&user_id=5678`. You may specify a maximum of 100 IDs. The returned list includes only those users that were banned or put in a timeout. The list is returned in the same order that you specified the IDs.
- `first` in `query` (integer): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100 items per page. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More
- `before` in `query` (string): The cursor used to get the previous page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): The list of users that were banned or put in a timeout.
  - `user_id` (string, required): The ID of the banned user.
  - `user_login` (string, required): The banned user’s login name.
  - `user_name` (string, required): The banned user’s display name.
  - `expires_at` (string, required): The UTC date and time (in RFC3339 format) of when the timeout expires, or an empty string if the user is permanently banned.
  - `created_at` (string, required): The UTC date and time (in RFC3339 format) of when the user was banned.
  - `reason` (string, required): The reason the user was banned or put in a timeout if the moderator provided one.
  - `moderator_id` (string, required): The ID of the moderator that banned the user or put them in a timeout.
  - `moderator_login` (string, required): The moderator’s login name.
  - `moderator_name` (string, required): The moderator’s display name.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s _after_ query parameter.

Error codes: 400, 401

## POST https://api.twitch.tv/helix/moderation/bans

Bans a user from participating in the specified broadcaster’s chat room or puts them in a timeout. For information about banning or putting users in a timeout, see Ban a User and Timeout a User. If the user is currently in a timeout, you can call this endpoint to change the duration of the timeout or ban them altogether. If the user is currently banned, you cannot call this method to put them in a timeout instead. To remove a ban or end a timeout, see Unban user. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:manage:banned_users** scope. * An app access token where the application, through a prior authorization, has the **moderator:manage:banned_users** and **user:bot** scopes for the user represented by the `moderator_id` query parameter.

Scopes listed: moderator:manage:banned_users, user:bot

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose chat room the user is being banned from.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the user ID in the user access token.

### Request body
- `data` (object, required): Identifies the user and type of ban.
  - `user_id` (string, required): The ID of the user to ban or put in a timeout.
  - `duration` (integer): To ban a user indefinitely, don’t include this field. To put a user in a timeout, include this field and specify the timeout period, in seconds. The minimum timeout is 1 second and the maximum is 1,209,600 seconds (2 weeks). To end a user’s timeout early, set this field to 1, or use the Unban user endpoint.
  - `reason` (string): The reason the you’re banning the user or putting them in a timeout. The text is user defined and is limited to a maximum of 500 characters.

### Response 200
- `data` (array of object, required): A list that contains the user you successfully banned or put in a timeout.
  - `broadcaster_id` (string, required): The broadcaster whose chat room the user was banned from chatting in.
  - `moderator_id` (string, required): The moderator that banned or put the user in the timeout.
  - `user_id` (string, required): The user that was banned or put in a timeout.
  - `created_at` (string, required): The UTC date and time (in RFC3339 format) that the ban or timeout was placed.
  - `end_time` (string, required): The UTC date and time (in RFC3339 format) that the timeout will end. Is **null** if the user was banned instead of being put in a timeout.

Error codes: 400, 401, 403, 409, 429

## DELETE https://api.twitch.tv/helix/moderation/bans

Removes the ban or timeout that was placed on the specified user. To ban a user, see Ban user. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:manage:banned_users** scope. * An app access token where the application, through a prior authorization, has the **moderator:manage:banned_users** and **user:bot** scopes for the user represented by the `moderator_id` query parameter.

Scopes listed: moderator:manage:banned_users, user:bot

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose chat room the user is banned from chatting in.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the user ID in the user access token.
- `user_id` in `query` (string, required): The ID of the user to remove the ban or timeout from.

### Response 204

Error codes: 400, 401, 403, 409, 429

## GET https://api.twitch.tv/helix/moderation/unban_requests

Gets a list of unban requests for a broadcaster’s channel. __Authorization:__ * Requires a user access token that includes the **moderator:read:unban_requests** or **moderator:manage:unban_requests** scope. * Query parameter `moderator_id` must match the `user_id` in the user access token.

Scopes listed: moderator:manage:unban_requests, moderator:read:unban_requests

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose channel is receiving unban requests.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s unban requests. This ID must match the user ID in the user access token.
- `status` in `query` (string, required): Filter by a status. * pending * approved * denied * acknowledged * canceled
- `user_id` in `query` (string): The ID used to filter what unban requests are returned.
- `after` in `query` (string): Cursor used to get next page of results. Pagination object in response contains cursor value.
- `first` in `query` (integer): The maximum number of items to return per page in response

### Response 200
- `data` (array of object, required): A list that contains information about the channel's unban requests.
  - `id` (string, required): Unban request ID.
  - `broadcaster_id` (string, required): User ID of broadcaster whose channel is receiving the unban request.
  - `broadcaster_name` (string, required): The broadcaster's display name.
  - `broadcaster_login` (string, required): The broadcaster's login name.
  - `moderator_id` (string, required): User ID of moderator who approved/denied the request.
  - `moderator_login` (string, required): The moderator's login name.
  - `moderator_name` (string, required): The moderator's display name.
  - `user_id` (string, required): User ID of the requestor who is asking for an unban.
  - `user_login` (string, required): The user's login name.
  - `user_name` (string, required): The user's display name.
  - `text` (string, required): Text of the request from the requesting user.
  - `status` (string, required): Status of the request. One of: * pending * approved * denied * acknowledged * canceled
  - `created_at` (string, required): Timestamp of when the unban request was created.
  - `resolved_at` (string, required): Timestamp of when moderator/broadcaster approved or denied the request.
  - `resolution_text` (string, required): Text input by the resolver (moderator) of the unban. request
- `pagination` (object): Contains information used to page through a list of results. The object is empty if there are no more pages left to page through.
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s after query parameter.

Error codes: 400, 401

## PATCH https://api.twitch.tv/helix/moderation/unban_requests

Resolves an unban request by approving or denying it. __Authorization:__ * Requires a user access token that includes the **moderator:manage:unban_requests** scope. * Query parameter `moderator_id` must match the `user_id` in theuser access token.

Scopes listed: moderator:manage:unban_requests

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose channel is approving or denying the unban request.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s unban requests. This ID must match the user ID in the user access token.
- `unban_request_id` in `query` (string, required): The ID of the Unban Request to resolve.
- `status` in `query` (string, required): Resolution status. * approved * denied
- `resolution_text` in `query` (string): Message supplied by the unban request resolver. The message is limited to a maximum of 500 characters.

### Response 200
- `data` (array of object, required): 
  - `id` (string, required): Unban request ID.
  - `broadcaster_id` (string, required): User ID of broadcaster whose channel is receiving the unban request.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `moderator_id` (string, required): User ID of moderator who approved/denied the request.
  - `moderator_login` (string, required): The moderator’s login name.
  - `moderator_name` (string, required): The moderator’s display name.
  - `user_id` (string, required): User ID of the requestor who is asking for an unban.
  - `user_login` (string, required): The user’s login name.
  - `user_name` (string, required): The user’s display name.
  - `text` (string, required): Text of the request from the requesting user.
  - `status` (string, required): Status of the request. One of: * approved * denied
  - `created_at` (string, required): Timestamp of when the unban request was created.
  - `resolved_at` (string, required): Timestamp of when moderator/broadcaster approved or denied the request.
  - `resolution_text` (string, required): Text input by the resolver (moderator) of the unban request.

Error codes: 400, 401, 404

## GET https://api.twitch.tv/helix/moderation/blocked_terms

Gets the broadcaster’s list of non-private, blocked words or phrases. These are the terms that the broadcaster or moderator added manually or that were denied by AutoMod. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:read:blocked_terms** or **moderator:manage:blocked_terms** scope. * An app access token where the application, through a prior authorization, has the **moderator:read:blocked_terms** or **moderator:manage:blocked_terms** scope for the user represented by the `moderator_id` query parameter.

Scopes listed: moderator:manage:blocked_terms, moderator:read:blocked_terms

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose blocked terms you’re getting.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the user ID in the user access token.
- `first` in `query` (integer): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100 items per page. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value.

### Response 200
- `data` (array of object, required): The list of blocked terms. The list is in descending order of when they were created (see the `created_at` timestamp).
  - `broadcaster_id` (string, required): The broadcaster that owns the list of blocked terms.
  - `moderator_id` (string, required): The moderator that blocked the word or phrase from being used in the broadcaster’s chat room.
  - `id` (string, required): An ID that identifies this blocked term.
  - `text` (string, required): The blocked word or phrase.
  - `created_at` (string, required): The UTC date and time (in RFC3339 format) that the term was blocked.
  - `updated_at` (string, required): The UTC date and time (in RFC3339 format) that the term was updated. When the term is added, this timestamp is the same as `created_at`. The timestamp changes as AutoMod continues to deny the term.
  - `expires_at` (string, required): The UTC date and time (in RFC3339 format) that the blocked term is set to expire. After the block expires, users may use the term in the broadcaster’s chat room. This field is **null** if the term was added manually or was permanently blocked by AutoMod.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s _after_ query parameter.

Error codes: 400, 401, 403

## POST https://api.twitch.tv/helix/moderation/blocked_terms

Adds a word or phrase to the broadcaster’s list of blocked terms. These are the terms that the broadcaster doesn’t want used in their chat room. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:manage:blocked_terms** scope. * An app access token where the application, through a prior authorization, has the **moderator:manage:blocked_terms** scope for the user represented by the `moderator_id` query parameter.

Scopes listed: moderator:manage:blocked_terms

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the list of blocked terms.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the user ID in the user access token.

### Request body
- `text` (string, required): The word or phrase to block from being used in the broadcaster’s chat room. The term must contain a minimum of 2 characters and may contain up to a maximum of 500 characters. Terms may include a wildcard character (\*). The wildcard character must appear at the beginning or end of a word or set of characters. For example, \*foo or foo\*. If the blocked term already exists, the response contains the existing blocked term.

### Response 200
- `data` (array of object, required): A list that contains the single blocked term that the broadcaster added.
  - `broadcaster_id` (string, required): The broadcaster that owns the list of blocked terms.
  - `moderator_id` (string, required): The moderator that blocked the word or phrase from being used in the broadcaster’s chat room.
  - `id` (string, required): An ID that identifies this blocked term.
  - `text` (string, required): The blocked word or phrase.
  - `created_at` (string, required): The UTC date and time (in RFC3339 format) that the term was blocked.
  - `updated_at` (string, required): The UTC date and time (in RFC3339 format) that the term was updated. When the term is added, this timestamp is the same as `created_at`. The timestamp changes as AutoMod continues to deny the term.
  - `expires_at` (string, required): The UTC date and time (in RFC3339 format) that the blocked term is set to expire. After the block expires, users may use the term in the broadcaster’s chat room. This field is **null** if the term was added manually or was permanently blocked by AutoMod.

Error codes: 400, 401, 403

## DELETE https://api.twitch.tv/helix/moderation/blocked_terms

Removes the word or phrase from the broadcaster’s list of blocked terms. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:manage:blocked_terms** scope. * An app access token where the application, through a prior authorization, has the **moderator:manage:blocked_terms** scope for the user represented by the `moderator_id` query parameter.

Scopes listed: moderator:manage:blocked_terms

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the list of blocked terms.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the user ID in the user access token.
- `id` in `query` (string, required): The ID of the blocked term to remove from the broadcaster’s list of blocked terms.

### Response 204

Error codes: 400, 401, 403

## DELETE https://api.twitch.tv/helix/moderation/chat

Removes a single chat message or all chat messages from the broadcaster’s chat room. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:manage:chat_messages** scope. * An app access token where the application, through a prior authorization, has the **moderator:manage:chat_messages** scope for the user represented by the `moderator_id` query parameter.

Scopes listed: moderator:manage:chat_messages

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the chat room to remove messages from.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the user ID in the user access token.
- `message_id` in `query` (string): The ID of the message to remove. The `id` tag in the PRIVMSG tag contains the message’s ID. Restrictions: * The message must have been created within the last 6 hours. * The message must not belong to the broadcaster. * The message must not belong to another moderator. If not specified, the request removes all messages in the broadcaster’s chat room.

### Response 204

Error codes: 400, 401, 403, 404

## GET https://api.twitch.tv/helix/moderation/channels

Gets a list of channels that the specified user has moderator privileges in. __Authorization:__ Requires one of the following: * A user access token that includes the **user:read:moderated_channels**. The user ID associated with the token must match the `user_id` in the query parameter. * An app access token where the application, through a prior authorization, has the **user:read:moderated_channels** scope for the user represented by the `user_id` query parameter.

Scopes listed: user:read:moderated_channels

### Parameters
- `user_id` in `query` (string, required): A user’s ID. Returns the list of channels that this user has moderator privileges in. This ID must match the user ID in the user OAuth token
- `after` in `query` (string): The cursor used to get the next page of results. The Pagination object in the response contains the cursor’s value.
- `first` in `query` (integer): The maximum number of items to return per page in the response. Minimum page size is 1 item per page and the maximum is 100\. The default is 20.

### Response 200
- `data` (array of object, required): The list of channels that the user has moderator privileges in.
  - `broadcaster_id` (string, required): An ID that uniquely identifies the channel this user can moderate.
  - `broadcaster_login` (string, required): The channel’s login name.
  - `broadcaster_name` (string, required): The channels’ display name.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through.
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s after query parameter.

Error codes: 400, 401, 500

## GET https://api.twitch.tv/helix/moderation/moderators

Gets all users allowed to moderate the broadcaster’s chat room. __Authorization:__ Requires a user access token that includes the **moderation:read** scope. If your app also adds and removes moderators, you can use the **channel:manage:moderators** scope instead.

Scopes listed: channel:manage:moderators, moderation:read

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose list of moderators you want to get. This ID must match the user ID in the access token.
- `user_id` in `query` (array of string): A list of user IDs used to filter the results. To specify more than one ID, include this parameter for each moderator you want to get. For example, `user_id=1234&user_id=5678`. You may specify a maximum of 100 IDs. The returned list includes only the users from the list who are moderators in the broadcaster’s channel. The list is returned in the same order as you specified the IDs.
- `first` in `query` (string): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100 items per page. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): The list of moderators.
  - `user_id` (string, required): The ID of the user that has permission to moderate the broadcaster’s channel.
  - `user_login` (string, required): The user’s login name.
  - `user_name` (string, required): The user’s display name.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s _after_ query parameter.

Error codes: 400, 401

## POST https://api.twitch.tv/helix/moderation/moderators

Adds a moderator to the broadcaster’s chat room. **Rate Limits**: The broadcaster may add a maximum of 10 moderators within a 10-second window. __Authorization:__ Requires a user access token that includes the **channel:manage:moderators** scope.

Scopes listed: channel:manage:moderators

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the chat room. This ID must match the user ID in the access token.
- `user_id` in `query` (string, required): The ID of the user to add as a moderator in the broadcaster’s chat room.

### Response 204

Error codes: 400, 401, 422, 429

## DELETE https://api.twitch.tv/helix/moderation/moderators

Removes a moderator from the broadcaster’s chat room. **Rate Limits**: The broadcaster may remove a maximum of 10 moderators within a 10-second window. __Authorization:__ Requires a user access token that includes the **channel:manage:moderators** scope.

Scopes listed: channel:manage:moderators

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the chat room. This ID must match the user ID in the access token.
- `user_id` in `query` (string, required): The ID of the user to remove as a moderator from the broadcaster’s chat room.

### Response 204

Error codes: 400, 401, 429

## PUT https://api.twitch.tv/helix/moderation/shield_mode

Activates or deactivates the broadcaster’s Shield Mode. Twitch’s Shield Mode feature is like a panic button that broadcasters can push to protect themselves from chat abuse coming from one or more accounts. When activated, Shield Mode applies the overrides that the broadcaster configured in the Twitch UX. If the broadcaster hasn’t configured Shield Mode, it applies default overrides. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:manage:shield_mode** scope. The user ID associated with the token must match the `moderator_id` in the query parameter. * An app access token where the application, through a prior authorization, has the **moderator:manage:shield_mode** scope for the user represented by the `moderator_id` query parameter.

Scopes listed: moderator:manage:shield_mode

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose Shield Mode you want to activate or deactivate.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that is one of the broadcaster’s moderators. This ID must match the user ID in the access token.

### Request body
- `is_active` (boolean, required): A Boolean value that determines whether to activate Shield Mode. Set to **true** to activate Shield Mode; otherwise, **false** to deactivate Shield Mode.

### Response 200
- `data` (array of object, required): A list that contains a single object with the broadcaster’s updated Shield Mode status.
  - `is_active` (boolean, required): A Boolean value that determines whether Shield Mode is active. Is **true** if Shield Mode is active; otherwise, **false**.
  - `moderator_id` (string, required): An ID that identifies the moderator that last activated Shield Mode.
  - `moderator_login` (string, required): The moderator’s login name.
  - `moderator_name` (string, required): The moderator’s display name.
  - `last_activated_at` (string, required): The UTC timestamp (in RFC3339 format) of when Shield Mode was last activated.

Error codes: 400, 401, 403

## GET https://api.twitch.tv/helix/moderation/shield_mode

Gets the broadcaster’s Shield Mode activation status. To receive notification when the broadcaster activates and deactivates Shield Mode, subscribe to the channel.shield_mode.begin and channel.shield_mode.end subscription types. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:read:shield_mode** or **moderator:manage:shield_mode** scope. The user ID associated with the token must match the `moderator_id` in the query parameter. * An app access token where the application, through a prior authorization, has the **moderator:read:shield_mode** or **moderator:manage:shield_mode** scope for the user represented by the `moderator_id` query parameter.

Scopes listed: moderator:manage:shield_mode, moderator:read:shield_mode

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose Shield Mode activation status you want to get.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that is one of the broadcaster’s moderators. This ID must match the user ID in the access token.

### Response 200
- `data` (array of object, required): A list that contains a single object with the broadcaster’s Shield Mode status.
  - `is_active` (boolean, required): A Boolean value that determines whether Shield Mode is active. Is **true** if the broadcaster activated Shield Mode; otherwise, **false**.
  - `moderator_id` (string, required): An ID that identifies the moderator that last activated Shield Mode. Is an empty string if Shield Mode hasn’t been previously activated.
  - `moderator_login` (string, required): The moderator’s login name. Is an empty string if Shield Mode hasn’t been previously activated.
  - `moderator_name` (string, required): The moderator’s display name. Is an empty string if Shield Mode hasn’t been previously activated.
  - `last_activated_at` (string, required): The UTC timestamp (in RFC3339 format) of when Shield Mode was last activated. Is an empty string if Shield Mode hasn’t been previously activated.

Error codes: 400, 401, 403

## POST https://api.twitch.tv/helix/moderation/warnings

Warns a user in the specified broadcaster’s chat room, preventing them from chat interaction until the warning is acknowledged. New warnings can be issued to a user when they already have a warning in the channel (new warning will replace old warning). __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:manage:warnings** scope. The user ID associated with the token must match the `moderator_id` in the query parameter. * An app access token where the application, through a prior authorization, has the **moderator:manage:warnings** scope for the user represented by the `moderator_id` query parameter.

Scopes listed: moderator:manage:warnings

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the channel in which the warning will take effect.
- `moderator_id` in `query` (string, required): The ID of the twitch user who requested the warning.

### Request body
- `data` (object, required): A list that contains information about the warning.
  - `user_id` (string, required): The ID of the twitch user to be warned.
  - `reason` (string, required): A custom reason for the warning. **Max 500 chars.**

### Response 200
- `data` (array of object, required): A list that contains information about the warning.
  - `broadcaster_id` (string, required): The ID of the channel in which the warning will take effect.
  - `user_id` (string, required): The ID of the warned user.
  - `moderator_id` (string, required): The ID of the user who applied the warning.
  - `reason` (string, required): The reason provided for warning.

Error codes: 400, 401, 403, 409, 429, 500

## POST https://api.twitch.tv/helix/moderation/suspicious_users

NEW Adds a suspicious user status to a chatter on the broadcaster’s channel. __Authorization:__ Requires an app access token or user access token that includes the **moderator:manage:suspicious_users** scope.

Scopes listed: moderator:manage:suspicious_users

### Parameters
- `broadcaster_id` in `query` (string, required): The user ID of the broadcaster, indicating the channel where the status is being applied.
- `moderator_id` in `query` (string, required): The user ID of the moderator who is applying the status.

### Request body
- `user_id` (string, required): The ID of the user being given the suspicious status.
- `status` (string, required): The type of suspicious status. Possible values are: ACTIVE_MONITORING, RESTRICTED Values: "ACTIVE_MONITORING", "RESTRICTED"

### Response 200
- `data` (array of object, required): An array with one object containing information about the suspicious user action.
  - `user_id` (string, required): The ID of the user being given the suspicious status.
  - `broadcaster_id` (string, required): The user ID of the broadcaster indicating in which channel the status is being applied.
  - `moderator_id` (string, required): The user ID of the moderator who applied the last status.
  - `updated_at` (string, required): The timestamp of the last time this user’s status was updated.
  - `status` (string, required): The type of suspicious status. Possible values are: ACTIVE_MONITORING, RESTRICTED Values: "ACTIVE_MONITORING", "RESTRICTED"
  - `types` (array of string, required): An array of strings representing the type(s) of suspicious user this is. Possible values are: MANUALLY_ADDED, DETECTED_BAN_EVADER, DETECTED_SUS_CHATTER, BANNED_IN_SHARED_CHANNEL

Error codes: 400, 401, 403

## DELETE https://api.twitch.tv/helix/moderation/suspicious_users

NEW Remove a suspicious user status from a chatter on broadcaster’s channel. __Authorization:__ Requires an app access token or user access token that includes the **moderator:manage:suspicious_users** scope.

Scopes listed: moderator:manage:suspicious_users

### Parameters
- `broadcaster_id` in `query` (string, required): The user ID of the broadcaster, indicating the channel where the status is being removed.
- `moderator_id` in `query` (string, required): The user ID of the moderator who is removing the status.
- `user_id` in `query` (string, required): The ID of the user having the suspicious status removed.

### Response 200
- `data` (array of object, required): An array with one object containing information about the suspicious user action.
  - `user_id` (string, required): The ID of the user having the suspicious status removed.
  - `broadcaster_id` (string, required): The user ID of the broadcaster indicating in which channel the status is being removed.
  - `moderator_id` (string, required): The user ID of the moderator who modified the last status.
  - `updated_at` (string, required): The timestamp of the last time this user’s status was updated.
  - `status` (string, required): The type of suspicious status. Possible values are: NO_TREATMENT Values: "NO_TREATMENT"
  - `types` (array of string, required): An array of strings representing the type(s) of suspicious user this is. Possible values are: MANUALLY_ADDED, DETECTED_BAN_EVADER, DETECTED_SUS_CHATTER, BANNED_IN_SHARED_CHANNEL

Error codes: 400, 401, 403
