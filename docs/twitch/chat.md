## GET https://api.twitch.tv/helix/chat/chatters

Gets the list of users that are connected to the broadcaster’s chat session. **NOTE**: There is a delay between when users join and leave a chat and when the list is updated accordingly. To determine whether a user is a moderator or VIP, use the Get Moderators and Get VIPs endpoints. You can check the roles of up to 100 users. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:read:chatters** scope. * An app access token where the application, through a prior authorization, has the **moderator:read:chatters** scope for the user represented by the `moderator_id` query parameter.

Scopes listed: moderator:read:chatters

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose list of chatters you want to get.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or one of the broadcaster’s moderators. This ID must match the user ID in the user access token.
- `first` in `query` (integer): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 1,000\. The default is 100.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): The list of users that are connected to the broadcaster’s chat room. The list is empty if no users are connected to the chat room.
  - `user_id` (string, required): The ID of a user that’s connected to the broadcaster’s chat room.
  - `user_login` (string, required): The user’s login name.
  - `user_name` (string, required): The user’s display name.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s _after_ query parameter.
- `total` (integer, required): The total number of users that are connected to the broadcaster’s chat room. As you page through the list, the number of users may change as users join and leave the chat room.

Error codes: 400, 401, 403

## GET https://api.twitch.tv/helix/chat/emotes

Gets the broadcaster’s list of custom emotes. Broadcasters create these custom emotes for users who subscribe to or follow the channel or cheer Bits in the channel’s chat window. Learn More For information about the custom emotes, see subscriber emotes, Bits tier emotes, and follower emotes. **NOTE:** With the exception of custom follower emotes, users may use custom emotes in any Twitch chat. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `broadcaster_id` in `query` (string, required): An ID that identifies the broadcaster whose emotes you want to get.

### Response 200
- `data` (array of object, required): The list of emotes that the specified broadcaster created. If the broadcaster hasn't created custom emotes, the list is empty.
  - `id` (string, required): An ID that identifies this emote.
  - `name` (string, required): The name of the emote. This is the name that viewers type in the chat window to get the emote to appear.
  - `images` (object, required): The image URLs for the emote. These image URLs always provide a static, non-animated emote image with a light background. **NOTE:** You should use the templated URL in the `template` field to fetch the image instead of using these URLs.
    - `url_1x` (string, required): A URL to the small version (28px x 28px) of the emote.
    - `url_2x` (string, required): A URL to the medium version (56px x 56px) of the emote.
    - `url_4x` (string, required): A URL to the large version (112px x 112px) of the emote.
  - `tier` (string, required): The subscriber tier at which the emote is unlocked. This field contains the tier information only if `emote_type` is set to `subscriptions`, otherwise, it's an empty string.
  - `emote_type` (string, required): The type of emote. The possible values are: * bitstier — A custom Bits tier emote. * follower — A custom follower emote. * subscriptions — A custom subscriber emote. Values: "bitstier", "follower", "subscriptions"
  - `emote_set_id` (string, required): An ID that identifies the emote set that the emote belongs to.
  - `format` (array of string, required): The formats that the emote is available in. For example, if the emote is available only as a static PNG, the array contains only `static`. But if the emote is available as a static PNG and an animated GIF, the array contains `static` and `animated`. The possible formats are: * animated — An animated GIF is available for this emote. * static — A static PNG file is available for this emote.
  - `scale` (array of string, required): The sizes that the emote is available in. For example, if the emote is available in small and medium sizes, the array contains 1.0 and 2.0\. Possible sizes are: * 1.0 — A small version (28px x 28px) is available. * 2.0 — A medium version (56px x 56px) is available. * 3.0 — A large version (112px x 112px) is available.
  - `theme_mode` (array of string, required): The background themes that the emote is available in. Possible themes are: * dark * light
- `template` (string, required): A templated URL. Use the values from the `id`, `format`, `scale`, and `theme_mode` fields to replace the like-named placeholder strings in the templated URL to create a CDN (content delivery network) URL that you use to fetch the emote. For information about what the template looks like and how to use it to fetch emotes, see Emote CDN URL format. You should use this template instead of using the URLs in the `images` object.

Error codes: 400, 401

## GET https://api.twitch.tv/helix/chat/emotes/global

Gets the list of global emotes. Global emotes are Twitch-created emotes that users can use in any Twitch chat. Learn More __Authorization:__ Requires an app access token or user access token. __Request Query Parameters:__ None

### Response 200
- `data` (array of object, required): The list of global emotes.
  - `id` (string, required): An ID that identifies this emote.
  - `name` (string, required): The name of the emote. This is the name that viewers type in the chat window to get the emote to appear.
  - `images` (object, required): The image URLs for the emote. These image URLs always provide a static, non-animated emote image with a light background. **NOTE:** You should use the templated URL in the `template` field to fetch the image instead of using these URLs.
    - `url_1x` (string, required): A URL to the small version (28px x 28px) of the emote.
    - `url_2x` (string, required): A URL to the medium version (56px x 56px) of the emote.
    - `url_4x` (string, required): A URL to the large version (112px x 112px) of the emote.
  - `format` (array of string, required): The formats that the emote is available in. For example, if the emote is available only as a static PNG, the array contains only `static`. But if the emote is available as a static PNG and an animated GIF, the array contains `static` and `animated`. The possible formats are: * animated — An animated GIF is available for this emote. * static — A static PNG file is available for this emote.
  - `scale` (array of string, required): The sizes that the emote is available in. For example, if the emote is available in small and medium sizes, the array contains 1.0 and 2.0\. Possible sizes are: * 1.0 — A small version (28px x 28px) is available. * 2.0 — A medium version (56px x 56px) is available. * 3.0 — A large version (112px x 112px) is available.
  - `theme_mode` (array of string, required): The background themes that the emote is available in. Possible themes are: * dark * light
- `template` (string, required): A templated URL. Use the values from the `id`, `format`, `scale`, and `theme_mode` fields to replace the like-named placeholder strings in the templated URL to create a CDN (content delivery network) URL that you use to fetch the emote. For information about what the template looks like and how to use it to fetch emotes, see Emote CDN URL format. You should use this template instead of using the URLs in the `images` object.

Error codes: 401

## GET https://api.twitch.tv/helix/chat/emotes/set

Gets emotes for one or more specified emote sets. An emote set groups emotes that have a similar context. For example, Twitch places all the subscriber emotes that a broadcaster uploads for their channel in the same emote set. Learn More __Authorization:__ Requires an app access token or user access token.

### Parameters
- `emote_set_id` in `query` (array of string, required): An ID that identifies the emote set to get. Include this parameter for each emote set you want to get. For example, `emote_set_id=1234&emote_set_id=5678`. You may specify a maximum of 25 IDs. The response contains only the IDs that were found and ignores duplicate IDs. To get emote set IDs, use the Get Channel Emotes API.

### Response 200
- `data` (array of object, required): The list of emotes found in the specified emote sets. The list is empty if none of the IDs were found. The list is in the same order as the set IDs specified in the request. Each set contains one or more emoticons.
  - `id` (string, required): An ID that uniquely identifies this emote.
  - `name` (string, required): The name of the emote. This is the name that viewers type in the chat window to get the emote to appear.
  - `images` (object, required): The image URLs for the emote. These image URLs always provide a static, non-animated emote image with a light background. **NOTE:** You should use the templated URL in the `template` field to fetch the image instead of using these URLs.
    - `url_1x` (string, required): A URL to the small version (28px x 28px) of the emote.
    - `url_2x` (string, required): A URL to the medium version (56px x 56px) of the emote.
    - `url_4x` (string, required): A URL to the large version (112px x 112px) of the emote.
  - `emote_type` (string, required): The type of emote. The possible values are: * bitstier — A Bits tier emote. * follower — A follower emote. * subscriptions — A subscriber emote. Values: "bitstier", "follower", "subscriptions"
  - `emote_set_id` (string, required): An ID that identifies the emote set that the emote belongs to.
  - `owner_id` (string, required): The ID of the broadcaster who owns the emote.
  - `format` (array of string, required): The formats that the emote is available in. For example, if the emote is available only as a static PNG, the array contains only `static`. But if the emote is available as a static PNG and an animated GIF, the array contains `static` and `animated`. The possible formats are: * animated — An animated GIF is available for this emote. * static — A static PNG file is available for this emote.
  - `scale` (array of string, required): The sizes that the emote is available in. For example, if the emote is available in small and medium sizes, the array contains 1.0 and 2.0\. Possible sizes are: * 1.0 — A small version (28px x 28px) is available. * 2.0 — A medium version (56px x 56px) is available. * 3.0 — A large version (112px x 112px) is available.
  - `theme_mode` (array of string, required): The background themes that the emote is available in. Possible themes are: * dark * light
- `template` (string, required): A templated URL. Use the values from the `id`, `format`, `scale`, and `theme_mode` fields to replace the like-named placeholder strings in the templated URL to create a CDN (content delivery network) URL that you use to fetch the emote. For information about what the template looks like and how to use it to fetch emotes, see Emote CDN URL format. You should use this template instead of using the URLs in the `images` object.

Error codes: 400, 401

## GET https://api.twitch.tv/helix/chat/badges

Gets the broadcaster’s list of custom chat badges. The list is empty if the broadcaster hasn’t created custom chat badges. For information about custom badges, see subscriber badges and Bits badges. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose chat badges you want to get.

### Response 200
- `data` (array of object, required): The list of chat badges. The list is sorted in ascending order by `set_id`, and within a set, the list is sorted in ascending order by `id`.
  - `set_id` (string, required): An ID that identifies this set of chat badges. For example, Bits or Subscriber.
  - `versions` (array of object, required): The list of chat badges in this set.
    - `id` (string, required): An ID that identifies this version of the badge. The ID can be any value. For example, for Bits, the ID is the Bits tier level, but for World of Warcraft, it could be Alliance or Horde.
    - `image_url_1x` (string, required): A URL to the small version (18px x 18px) of the badge.
    - `image_url_2x` (string, required): A URL to the medium version (36px x 36px) of the badge.
    - `image_url_4x` (string, required): A URL to the large version (72px x 72px) of the badge.
    - `title` (string, required): The title of the badge.
    - `description` (string, required): The description of the badge.
    - `click_action` (string, required): The action to take when clicking on the badge. Set to `null` if no action is specified.
    - `click_url` (string, required): The URL to navigate to when clicking on the badge. Set to `null` if no URL is specified.

Error codes: 400, 401

## GET https://api.twitch.tv/helix/chat/badges/global

Gets Twitch’s list of chat badges, which users may use in any channel’s chat room. For information about chat badges, see Twitch Chat Badges Guide. __Authorization:__ Requires an app access token or user access token. __Request Query Parameters:__ None

### Response 200
- `data` (array of object, required): The list of chat badges. The list is sorted in ascending order by `set_id`, and within a set, the list is sorted in ascending order by `id`.
  - `set_id` (string, required): An ID that identifies this set of chat badges. For example, Bits or Subscriber.
  - `versions` (array of object, required): The list of chat badges in this set.
    - `id` (string, required): An ID that identifies this version of the badge. The ID can be any value. For example, for Bits, the ID is the Bits tier level, but for World of Warcraft, it could be Alliance or Horde.
    - `image_url_1x` (string, required): A URL to the small version (18px x 18px) of the badge.
    - `image_url_2x` (string, required): A URL to the medium version (36px x 36px) of the badge.
    - `image_url_4x` (string, required): A URL to the large version (72px x 72px) of the badge.
    - `title` (string, required): The title of the badge.
    - `description` (string, required): The description of the badge.
    - `click_action` (string, required): The action to take when clicking on the badge. Set to `null` if no action is specified.
    - `click_url` (string, required): The URL to navigate to when clicking on the badge. Set to `null` if no URL is specified.

Error codes: 401

## GET https://api.twitch.tv/helix/chat/settings

Gets the broadcaster’s chat settings. For an overview of chat settings, see Chat Commands for Broadcasters and Moderators and Moderator Preferences. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose chat settings you want to get.
- `moderator_id` in `query` (string): The ID of the broadcaster or one of the broadcaster’s moderators. This field is required only if you want to include the `non_moderator_chat_delay` and `non_moderator_chat_delay_duration` settings in the response. If you specify this field, this ID must match the user ID in the user access token.

### Response 200
- `data` (array of object, required): The list of chat settings. The list contains a single object with all the settings.
  - `broadcaster_id` (string, required): The ID of the broadcaster specified in the request.
  - `emote_mode` (boolean, required): A Boolean value that determines whether chat messages must contain only emotes. Is **true** if chat messages may contain only emotes; otherwise, **false**.
  - `follower_mode` (boolean, required): A Boolean value that determines whether the broadcaster restricts the chat room to followers only. Is **true** if the broadcaster restricts the chat room to followers only; otherwise, **false**. See the `follower_mode_duration` field for how long users must follow the broadcaster before being able to participate in the chat room.
  - `follower_mode_duration` (integer, required): The length of time, in minutes, that users must follow the broadcaster before being able to participate in the chat room. Is **null** if `follower_mode` is **false**.
  - `moderator_id` (string): The moderator’s ID. The response includes this field only if the request specifies a user access token that includes the **moderator:read:chat_settings** scope.
  - `non_moderator_chat_delay` (boolean): A Boolean value that determines whether the broadcaster adds a short delay before chat messages appear in the chat room. This gives chat moderators and bots a chance to remove them before viewers can see the message. See the `non_moderator_chat_delay_duration` field for the length of the delay. Is **true** if the broadcaster applies a delay; otherwise, **false**. The response includes this field only if the request specifies a user access token that includes the **moderator:read:chat_settings** scope and the user in the _moderator_id_ query parameter is one of the broadcaster’s moderators.
  - `non_moderator_chat_delay_duration` (integer): The amount of time, in seconds, that messages are delayed before appearing in chat. Is **null** if `non_moderator_chat_delay` is **false**. The response includes this field only if the request specifies a user access token that includes the **moderator:read:chat_settings** scope and the user in the _moderator_id_ query parameter is one of the broadcaster’s moderators.
  - `slow_mode` (boolean, required): A Boolean value that determines whether the broadcaster limits how often users in the chat room are allowed to send messages. Is **true** if the broadcaster applies a delay; otherwise, **false**. See the `slow_mode_wait_time` field for the delay.
  - `slow_mode_wait_time` (integer, required): The amount of time, in seconds, that users must wait between sending messages. Is **null** if slow_mode is **false**.
  - `subscriber_mode` (boolean, required): A Boolean value that determines whether only users that subscribe to the broadcaster’s channel may talk in the chat room. Is **true** if the broadcaster restricts the chat room to subscribers only; otherwise, **false**.
  - `unique_chat_mode` (boolean, required): A Boolean value that determines whether the broadcaster requires users to post only unique messages in the chat room. Is **true** if the broadcaster requires unique messages only; otherwise, **false**.

Error codes: 400, 401

## PATCH https://api.twitch.tv/helix/chat/settings

Updates the broadcaster’s chat settings. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:manage:chat_settings** scope. The user ID associated with the token must match the `moderator_id` in the query parameter. * An app access token where the application, through a prior authorization, has the **moderator:manage:chat_settings** scope for the user represented by the `moderator_id` query parameter. __Request Body:__ All fields are optional. Specify only those fields that you want to update. To set the `slow_mode_wait_time` or `follower_mode_duration` field to its default value, set the corresponding `slow_mode` or `follower_mode` field to **true** (and don’t include the `slow_mode_wait_time` or `follower_mode_duration` field). To set the `slow_mode_wait_time`, `follower_mode_duration`, or `non_moderator_chat_delay_duration` field’s value, you must set the corresponding `slow_mode`, `follower_mode`, or `non_moderator_chat_delay` field to **true**. To remove the `slow_mode_wait_time`, `follower_mode_duration`, or `non_moderator_chat_delay_duration` field’s value, set the corresponding `slow_mode`, `follower_mode`, or `non_moderator_chat_delay` field to **false** (and don’t include the `slow_mode_wait_time`, `follower_mode_duration`, or `non_moderator_chat_delay_duration` field).

Scopes listed: moderator:manage:chat_settings

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose chat settings you want to update.
- `moderator_id` in `query` (string, required): The ID of a user that has permission to moderate the broadcaster’s chat room, or the broadcaster’s ID if they’re making the update. This ID must match the user ID in the user access token.

### Request body
- `emote_mode` (boolean): A Boolean value that determines whether chat messages must contain only emotes. Set to **true** if only emotes are allowed; otherwise, **false**. The default is **false**.
- `follower_mode` (boolean): A Boolean value that determines whether the broadcaster restricts the chat room to followers only. Set to **true** if the broadcaster restricts the chat room to followers only; otherwise, **false**. The default is **true**. To specify how long users must follow the broadcaster before being able to participate in the chat room, see the `follower_mode_duration` field.
- `follower_mode_duration` (integer): The length of time, in minutes, that users must follow the broadcaster before being able to participate in the chat room. Set only if `follower_mode` is **true**. Possible values are: 0 (no restriction) through 129600 (3 months). The default is 0.
- `non_moderator_chat_delay` (boolean): A Boolean value that determines whether the broadcaster adds a short delay before chat messages appear in the chat room. This gives chat moderators and bots a chance to remove them before viewers can see the message. Set to **true** if the broadcaster applies a delay; otherwise, **false**. The default is **false**. To specify the length of the delay, see the `non_moderator_chat_delay_duration` field.
- `non_moderator_chat_delay_duration` (integer): The amount of time, in seconds, that messages are delayed before appearing in chat. Set only if `non_moderator_chat_delay` is **true**. Possible values are: * 2 — 2 second delay (recommended) * 4 — 4 second delay * 6 — 6 second delay Values: 2, 4, 6
- `slow_mode` (boolean): A Boolean value that determines whether the broadcaster limits how often users in the chat room are allowed to send messages. Set to **true** if the broadcaster applies a wait period between messages; otherwise, **false**. The default is **false**. To specify the delay, see the `slow_mode_wait_time` field.
- `slow_mode_wait_time` (integer): The amount of time, in seconds, that users must wait between sending messages. Set only if `slow_mode` is **true**. Possible values are: 3 (3 second delay) through 120 (2 minute delay). The default is 30 seconds.
- `subscriber_mode` (boolean): A Boolean value that determines whether only users that subscribe to the broadcaster’s channel may talk in the chat room. Set to **true** if the broadcaster restricts the chat room to subscribers only; otherwise, **false**. The default is **false**.
- `unique_chat_mode` (boolean): A Boolean value that determines whether the broadcaster requires users to post only unique messages in the chat room. Set to **true** if the broadcaster allows only unique messages; otherwise, **false**. The default is **false**.

### Response 200
- `data` (array of object, required): The list of chat settings. The list contains a single object with all the settings.
  - `broadcaster_id` (string, required): The ID of the broadcaster specified in the request.
  - `emote_mode` (boolean, required): A Boolean value that determines whether chat messages must contain only emotes. Is **true** if chat messages may contain only emotes; otherwise, **false**.
  - `follower_mode` (boolean, required): A Boolean value that determines whether the broadcaster restricts the chat room to followers only. Is **true** if the broadcaster restricts the chat room to followers only; otherwise, **false**. See the `follower_mode_duration` field for how long users must follow the broadcaster before being able to participate in the chat room.
  - `follower_mode_duration` (integer, required): The length of time, in minutes, that users must follow the broadcaster before being able to participate in the chat room. Is **null** if `follower_mode` is **false**.
  - `moderator_id` (string): The moderator’s ID. The response includes this field only if the request specifies a user access token that includes the **moderator:read:chat_settings** scope.
  - `non_moderator_chat_delay` (boolean, required): A Boolean value that determines whether the broadcaster adds a short delay before chat messages appear in the chat room. This gives chat moderators and bots a chance to remove them before viewers can see the message. See the `non_moderator_chat_delay_duration` field for the length of the delay. Is **true** if the broadcaster applies a delay; otherwise, **false**.
  - `non_moderator_chat_delay_duration` (integer, required): The amount of time, in seconds, that messages are delayed before appearing in chat. Is **null** if `non_moderator_chat_delay` is **false**.
  - `slow_mode` (boolean, required): A Boolean value that determines whether the broadcaster limits how often users in the chat room are allowed to send messages. Is **true** if the broadcaster applies a delay; otherwise, **false**. See the `slow_mode_wait_time` field for the delay.
  - `slow_mode_wait_time` (integer, required): The amount of time, in seconds, that users must wait between sending messages. Is **null** if slow_mode is **false**.
  - `subscriber_mode` (boolean, required): A Boolean value that determines whether only users that subscribe to the broadcaster’s channel may talk in the chat room. Is **true** if the broadcaster restricts the chat room to subscribers only; otherwise, **false**.
  - `unique_chat_mode` (boolean, required): A Boolean value that determines whether the broadcaster requires users to post only unique messages in the chat room. Is **true** if the broadcaster requires unique messages only; otherwise, **false**.

Error codes: 400, 401, 403

## GET https://api.twitch.tv/helix/chat/emotes/user

Retrieves emotes available to the user across all channels. __Authorization:__ * Requires a user access token that includes the **user:read:emotes** scope. * Query parameter `user_id` must match the `user_id` in the user access token.

Scopes listed: user:read:emotes

### Parameters
- `user_id` in `query` (string, required): The ID of the user. This ID must match the user ID in the user access token.
- `after` in `query` (string): The cursor used to get the next page of results. The Pagination object in the response contains the cursor’s value.
- `broadcaster_id` in `query` (string): The User ID of a broadcaster you wish to get follower emotes of. Using this query parameter will guarantee inclusion of the broadcaster’s follower emotes in the response body. **Note:** If the user specified in `user_id` is subscribed to the broadcaster specified, their follower emotes will appear in the response body regardless if this query parameter is used.

### Response 200
- `data` (array of object, required): 
  - `id` (string, required): An ID that uniquely identifies this emote.
  - `name` (string, required): The case-sensitive name of the emote. This is the name that viewers type in the chat window to get the emote to appear.
  - `emote_type` (string, required): The type of emote. The possible values are: * **none** — No emote type was assigned to this emote. * **bitstier** — A Bits tier emote. * **follower** — A follower emote. * **subscriptions** — A subscriber emote. * **channelpoints** — An emote granted by using channel points. * **rewards** — An emote granted to the user through a special event. * **hypetrain** — An emote granted for participation in a Hype Train. * **prime** — An emote granted for linking an Amazon Prime account. * **turbo** — An emote granted for having Twitch Turbo. * **smilies** — Emoticons supported by Twitch. * **globals** — An emote accessible by everyone. * **owl2019** — Emotes related to Overwatch League 2019. * **twofactor** — Emotes granted by enabling two-factor authentication on an account. * **limitedtime** — Emotes that were granted for only a limited time. Values: "none", "bitstier", "follower", "subscriptions", "channelpoints", "rewards", "hypetrain", "prime", "turbo", "smilies", "globals", "owl2019", "twofactor", "limitedtime"
  - `emote_set_id` (string, required): An ID that identifies the emote set that the emote belongs to. If the emote does not belong to a set, this field will be an empty string.
  - `owner_id` (string, required): The ID of the broadcaster who owns the emote. If this emote does not have an owner, this field will be an empty string.
  - `format` (array of string, required): The formats that the emote is available in. For example, if the emote is available only as a static PNG, the array contains only static. But if the emote is available as a static PNG and an animated GIF, the array contains static and animated. * **animated** — An animated GIF is available for this emote. * **static** — A static PNG file is available for this emote.
  - `scale` (array of string, required): The sizes that the emote is available in. For example, if the emote is available in small and medium sizes, the array contains 1.0 and 2.0\. * **1.0** — A small version (28px x 28px) is available. * **2.0** — A medium version (56px x 56px) is available. * **3.0** — A large version (112px x 112px) is available.
  - `theme_mode` (array of string, required): The background themes that the emote is available in. * **dark** * **light**
- `template` (string, required): A templated URL. Uses the values from the _id_, _format_, _scale_, and _theme_mode_ fields to replace the like-named placeholder strings in the templated URL to create a CDN (content delivery network) URL that you use to fetch the emote. For information about what the template looks like and how to use it to fetch emotes, see Emote CDN URL format.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through. For more information about pagination support, see Twitch API Guide - Pagination.
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s after query parameter.

Error codes: 400, 401

## POST https://api.twitch.tv/helix/chat/announcements

Sends an announcement to the broadcaster’s chat room. **Rate Limits**: One announcement may be sent every 2 seconds.**NOTE:** When sending announcements during a Shared Chat session, behaviors differ depending on your authentication token type: * When using an _App Access Token_, announcements will only be sent to the source channel (defined by the `broadcaster_id` parameter) by default. Announcements can be sent to all channels by using the `for_source_only` parameter and setting it to `false`. * When using a _User Access Token_, announcements will be sent to all channels in the shared chat session, including the source channel. This behavior cannot be changed with this token type. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:manage:announcements** scope. * An app access token where the application, through prior authorizations, has: * The **moderator:manage:announcements** and **user:bot** scopes for the user represented by the `moderator_id` in the query parameter, and * The **channel:bot** scope for the user represented by the `broadcaster_id` query parameter.

Scopes listed: channel:bot, moderator:manage:announcements, user:bot

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the chat room to send the announcement to.
- `moderator_id` in `query` (string, required): The ID of a user who has permission to moderate the broadcaster’s chat room, or the broadcaster’s ID if they’re sending the announcement.

### Request body
- `message` (string, required): The announcement to make in the broadcaster’s chat room. Announcements are limited to a maximum of 500 characters; announcements longer than 500 characters are truncated.
- `color` (string): The color used to highlight the announcement. Possible case-sensitive values are: * blue * green * orange * purple * primary (default) If `color` is set to _primary_ or is not set, the channel’s accent color is used to highlight the announcement (see **Profile Accent Color** under profile settings, **Channel and Videos**, and **Brand**). Values: "blue", "green", "orange", "purple", "primary"
- `for_source_only` (boolean): **NOTE:** This parameter can only be set when utilizing an App Access Token. It cannot be specified when a User Access Token is used, and will instead result in an HTTP 400 error. Determines if the chat announcement is sent only to the source channel (defined by _broadcaster_id_) during a shared chat session. This has no effect if the announcement is not sent during a shared chat session. The default value when using an App Access Token is `true`. If you prefer to send an announcement to all channels in a shared chat session, set this parameter to `false`.

### Response 204

Error codes: 400, 401, 429

## POST https://api.twitch.tv/helix/chat/shoutouts

Sends a Shoutout to the specified broadcaster. Typically, you send Shoutouts when you or one of your moderators notice another broadcaster in your chat, the other broadcaster is coming up in conversation, or after they raid your broadcast. Twitch’s Shoutout feature is a great way for you to show support for other broadcasters and help them grow. Viewers who do not follow the other broadcaster will see a pop-up Follow button in your chat that they can click to follow the other broadcaster. Learn More **Rate Limits**: The broadcaster may send a Shoutout once every 2 minutes. They may send the same broadcaster a Shoutout once every 60 minutes. To receive notifications when a Shoutout is sent or received, subscribe to the channel.shoutout.create and channel.shoutout.receive subscription types. The **channel.shoutout.create** event includes cooldown periods that indicate when the broadcaster may send another Shoutout without exceeding the endpoint’s rate limit. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:manage:shoutouts** scope. * An app access token where the application, through prior authorizations, has: * The **moderator:manage:shoutouts** and **user:bot** scopes for the user represented by the `moderator_id` in the query parameter, and * The **channel:bot** scope for the user represented by the `broadcaster_id` query parameter.

Scopes listed: channel:bot, moderator:manage:shoutouts, user:bot

### Parameters
- `from_broadcaster_id` in `query` (string, required): The ID of the broadcaster that’s sending the Shoutout.
- `to_broadcaster_id` in `query` (string, required): The ID of the broadcaster that’s receiving the Shoutout.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that is one of the broadcaster’s moderators. This ID must match the user ID in the access token.

### Response 204

Error codes: 400, 401, 403, 429

## POST https://api.twitch.tv/helix/chat/messages

Sends a message to the broadcaster’s chat room. **NOTE:** When sending messages to a Shared Chat session, behaviors differ depending on your authentication token type: * When using an _App Access Token_, messages will only be sent to the source channel (defined by the `broadcaster_id` parameter) by default starting on May 19, 2025\. Messages can be sent to all channels by using the `for_source_only` parameter and setting it to `false`. * When using a _User Access Token_, messages will be sent to all channels in the shared chat session, including the source channel. This behavior cannot be changed with this token type. __Authorization:__ Requires one of the following: * A user access token that includes the **user:write:chat** scope. * An app access token where the application, through a prior authorization, has: * The **user:write:chat** scope and the **user:bot** scope for the user represented by the `sender_id` query parameter, and * The **channel:bot** scope for the user represented by the `broadcaster_id` query parameter, unless the user represented by the `sender_id` already has moderator status.

Scopes listed: channel:bot, user:bot, user:write:chat

### Request body
- `broadcaster_id` (string, required): The ID of the broadcaster whose chat room the message will be sent to.
- `sender_id` (string, required): The ID of the user sending the message. This ID must match the user ID in the user access token.
- `message` (string, required): The message to send. The message is limited to a maximum of 500 characters. Chat messages can also include emoticons. To include emoticons, use the name of the emote. The names are case sensitive. Don’t include colons around the name (e.g., :bleedPurple:). If Twitch recognizes the name, Twitch converts the name to the emote before writing the chat message to the chat room
- `reply_parent_message_id` (string): The ID of the chat message being replied to.
- `for_source_only` (boolean): **NOTE:** This parameter can only be set when utilizing an App Access Token. It cannot be specified when a User Access Token is used, and will instead result in an HTTP 400 error. Determines if the chat message is sent only to the source channel (defined by _broadcaster_id_) during a shared chat session. This has no effect if the message is not sent during a shared chat session. If this parameter is not set, the default value when using an App Access Token is `false`. On May 19, 2025 the default value for this parameter will be updated to `true`, and chat messages sent using an App Access Token will only be shared with the source channel by default. If you prefer to send a chat message to both channels in a shared chat session, make sure this parameter is explicitly set to `false` in your API request before May 19.
- `pin` (boolean): NEW If true, the message will be sent and immediately pinned. Default: false. Cannot be combined with `reply_parent_message_id` or `for_source_only`. When `pin` is true, additionally requires the `moderator:manage:chat_messages` scope and the sender must be the broadcaster or a moderator. Messages pinned via this endpoint are always pinned for 20 minutes. If the pin fails, the message is not sent.

### Response 200
- `data` (array of object, required): 
  - `message_id` (string, required): The message id for the message that was sent.
  - `is_sent` (boolean, required): If the message passed all checks and was sent.
  - `drop_reason` (object): The reason the message was dropped, if any.
    - `code` (string, required): Code for why the message was dropped.
    - `message` (string, required): Message for why the message was dropped.

Error codes: 400, 401, 403, 422, 429

## GET https://api.twitch.tv/helix/chat/pins

NEW Gets the currently pinned message for the specified broadcaster’s chat room, including message fragments. Only one mod-pinned message can be active per channel at a time. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:manage:chat_messages** or **moderator:read:chat_messages** scope. * An app access token where the application, through a prior authorization, has: * The **moderator:manage:chat_messages** or **moderator:read:chat_messages** scope, and the **user:bot** scope for the user represented by the `moderator_id` query parameter, and * The **channel:bot** scope for the user represented by the `broadcaster_id` query parameter.

Scopes listed: channel:bot, moderator:manage:chat_messages, moderator:read:chat_messages, user:bot

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the chat room.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room.

### Response 200
- `data` (array of object, required): Pinned messages. Empty if none pinned.
  - `message_id` (string, required): The ID of the pinned chat message.
  - `broadcaster_id` (string, required): The ID of the broadcaster.
  - `sender_user_id` (string, required): The ID of the user who sent the pinned message.
  - `sender_user_login` (string, required): The login of the user who sent the pinned message.
  - `sender_user_name` (string, required): The display name of the user who sent the pinned message.
  - `pinned_by_user_id` (string, required): The ID of the user who pinned the message.
  - `pinned_by_user_login` (string, required): The login of the user who pinned the message.
  - `pinned_by_user_name` (string, required): The display name of the user who pinned the message.
  - `message` (object, required): The pinned message content.
    - `text` (string, required): Plain text of the message.
    - `fragments` (array of object, required): Ordered list of message fragments.
      - `type` (string, required): The fragment type. Possible values: * text * emote * cheermote * mention
      - `text` (string, required): Fragment text.
      - `cheermote` (object, required): Cheermote metadata. Null if not a cheermote fragment.
      - `prefix` (string, required): The cheermote prefix.
      - `bits` (integer, required): The number of bits cheered.
      - `tier` (integer, required): The cheermote tier.
      - `emote` (object, required): Emote metadata. Null if not an emote fragment.
      - `id` (string, required): The emote ID.
      - `emote_set_id` (string, required): The emote set ID.
      - `owner_id` (string, required): The ID of the emote owner.
      - `format` (array of string, required): The emote formats available.
      - `mention` (object, required): Mention metadata. Null if not a mention fragment.
      - `user_id` (string, required): The mentioned user’s ID.
      - `user_login` (string, required): The mentioned user’s login.
      - `user_name` (string, required): The mentioned user’s display name.
  - `starts_at` (string, required): RFC3339 timestamp of when the message was pinned.
  - `ends_at` (string, required): RFC3339 expiry timestamp. Null if pinned until stream ends.
  - `updated_at` (string, required): RFC3339 timestamp of last update.

Error codes: 400, 401, 403, 500

## PUT https://api.twitch.tv/helix/chat/pins

NEW Pins a chat message to the top of the specified broadcaster’s chat room. Only one mod-pinned message can be active per channel at a time. If a mod-pinned message already exists, it is automatically replaced. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:manage:chat_messages** scope. * An app access token where the application, through a prior authorization, has: * The **moderator:manage:chat_messages** and **user:bot** scopes for the user represented by the `moderator_id` query parameter, and * The **channel:bot** scope for the user represented by the `broadcaster_id` query parameter.

Scopes listed: channel:bot, moderator:manage:chat_messages, user:bot

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the chat room.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room.
- `message_id` in `query` (string, required): The ID of the message to pin.
- `duration_seconds` in `query` (integer): The number of seconds the message should be pinned for. Minimum: 30\. Maximum: 1800\. If not specified, the message will be pinned until the stream ends.

### Response 204

Error codes: 400, 401, 403, 404, 409, 429

## PATCH https://api.twitch.tv/helix/chat/pins

NEW Updates the duration of an existing pinned chat message. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:manage:chat_messages** scope. * An app access token where the application, through a prior authorization, has: * The **moderator:manage:chat_messages** and **user:bot** scopes for the user represented by the `moderator_id` query parameter, and * The **channel:bot** scope for the user represented by the `broadcaster_id` query parameter.

Scopes listed: channel:bot, moderator:manage:chat_messages, user:bot

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the chat room.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room.
- `message_id` in `query` (string, required): The ID of the pinned message to update.
- `duration_seconds` in `query` (integer): The new number of seconds the message should remain pinned, starting from now. Minimum: 30\. Maximum: 1800\. If not specified, the message will be pinned until the stream ends.

### Response 204

Error codes: 400, 401, 403, 404, 429

## DELETE https://api.twitch.tv/helix/chat/pins

NEW Unpins a pinned chat message from the specified broadcaster’s chat room. __Authorization:__ Requires one of the following: * A user access token that includes the **moderator:manage:chat_messages** scope. * An app access token where the application, through a prior authorization, has: * The **moderator:manage:chat_messages** and **user:bot** scopes for the user represented by the `moderator_id` query parameter, and * The **channel:bot** scope for the user represented by the `broadcaster_id` query parameter.

Scopes listed: channel:bot, moderator:manage:chat_messages, user:bot

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that owns the chat room.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room.
- `message_id` in `query` (string, required): The ID of the message to unpin.

### Response 204

Error codes: 400, 401, 403, 404, 429

## GET https://api.twitch.tv/helix/chat/color

Gets the color used for the user’s name in chat. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `user_id` in `query` (array of string, required): The ID of the user whose username color you want to get. To specify more than one user, include the _user_id_ parameter for each user to get. For example, `&user_id=1234&user_id=5678`. The maximum number of IDs that you may specify is 100. The API ignores duplicate IDs and IDs that weren’t found.

### Response 200
- `data` (array of object, required): The list of users and the color code they use for their name.
  - `user_id` (string, required): An ID that uniquely identifies the user.
  - `user_login` (string, required): The user’s login name.
  - `user_name` (string, required): The user’s display name.
  - `color` (string, required): The Hex color code that the user uses in chat for their name. If the user hasn’t specified a color in their settings, the string is empty.

Error codes: 400, 401

## PUT https://api.twitch.tv/helix/chat/color

Updates the color used for the user’s name in chat. __Authorization:__ Requires a user access token that includes the **user:manage:chat_color** scope.

Scopes listed: user:manage:chat_color

### Parameters
- `user_id` in `query` (string, required): The ID of the user whose chat color you want to update. This ID must match the user ID in the access token.
- `color` in `query` (string, required): The color to use for the user's name in chat. All users may specify one of the following named color values. * blue * blue_violet * cadet_blue * chocolate * coral * dodger_blue * firebrick * golden_rod * green * hot_pink * orange_red * red * sea_green * spring_green * yellow_green Turbo and Prime users may specify a named color or a Hex color code like #9146FF. If you use a Hex color code, remember to URL encode it. Values: "blue", "blue_violet", "cadet_blue", "chocolate", "coral", "dodger_blue", "firebrick", "golden_rod", "green", "hot_pink", "orange_red", "red", "sea_green", "spring_green", "yellow_green"

### Response 204

Error codes: 400, 401
