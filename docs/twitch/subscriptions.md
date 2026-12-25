## GET https://api.twitch.tv/helix/subscriptions

Gets a list of users that subscribe to the specified broadcaster. __Authorization:__ Requires a user access token that includes the **channel:read:subscriptions** scope. A Twitch extensions may use an app access token if the broadcaster has granted the **channel:read:subscriptions** scope from within the Twitch Extensions manager.

Scopes listed: channel:read:subscriptions

### Parameters
- `broadcaster_id` in `query` (string, required): The broadcaster’s ID. This ID must match the user ID in the access token.
- `user_id` in `query` (array of string): Filters the list to include only the specified subscribers. To specify more than one subscriber, include this parameter for each subscriber. For example, `&user_id=1234&user_id=5678`. You may specify a maximum of 100 subscribers.
- `first` in `query` (string): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 100 items per page. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. Do not specify if you set the _user_id_ query parameter. The **Pagination** object in the response contains the cursor’s value. Read More
- `before` in `query` (string): The cursor used to get the previous page of results. Do not specify if you set the _user_id_ query parameter. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): The list of users that subscribe to the broadcaster. The list is empty if the broadcaster has no subscribers.
  - `broadcaster_id` (string, required): An ID that identifies the broadcaster.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `gifter_id` (string, required): The ID of the user that gifted the subscription to the user. Is an empty string if `is_gift` is **false**.
  - `gifter_login` (string, required): The gifter’s login name. Is an empty string if `is_gift` is **false**.
  - `gifter_name` (string, required): The gifter’s display name. Is an empty string if `is_gift` is **false**.
  - `is_gift` (boolean, required): A Boolean value that determines whether the subscription is a gift subscription. Is **true** if the subscription was gifted.
  - `plan_name` (string, required): The name of the subscription.
  - `tier` (string, required): The type of subscription. Possible values are: * 1000 — Tier 1 * 2000 — Tier 2 * 3000 — Tier 3 Values: "1000", "2000", "3000"
  - `user_id` (string, required): An ID that identifies the subscribing user.
  - `user_name` (string, required): The user’s display name.
  - `user_login` (string, required): The user’s login name.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next or previous page of results. Use the cursor to set the request’s _after_ or _before_ query parameter depending on whether you’re paging forwards or backwards.
- `points` (integer, required): The current number of subscriber points earned by this broadcaster. Points are based on the subscription tier of each user that subscribes to this broadcaster. For example, a Tier 1 subscription is worth 1 point, Tier 2 is worth 2 points, and Tier 3 is worth 6 points. The number of points determines the number of emote slots that are unlocked for the broadcaster (see Subscriber Emote Slots). If the `user_id` query parameter is used, this field will be null.
- `total` (integer, required): The total number of users that subscribe to this broadcaster. If the `user_id` query parameter is used, this field will be null.

Error codes: 400, 401

## GET https://api.twitch.tv/helix/subscriptions/user

Checks whether the user subscribes to the broadcaster’s channel. __Authorization:__ Requires a user access token that includes the **user:read:subscriptions** scope.

Scopes listed: user:read:subscriptions

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of a partner or affiliate broadcaster.
- `user_id` in `query` (string, required): The ID of the user that you’re checking to see whether they subscribe to the broadcaster in _broadcaster_id_. This ID must match the user ID in the access Token.

### Response 200
- `data` (array of object, required): A list that contains a single object with information about the user’s subscription.
  - `broadcaster_id` (string, required): An ID that identifies the broadcaster.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `gifter_id` (string): The ID of the user that gifted the subscription. The object includes this field only if `is_gift` is **true**.
  - `gifter_login` (string): The gifter’s login name. The object includes this field only if `is_gift` is **true**.
  - `gifter_name` (string): The gifter’s display name. The object includes this field only if `is_gift` is **true**.
  - `is_gift` (boolean, required): A Boolean value that determines whether the subscription is a gift subscription. Is **true** if the subscription was gifted.
  - `tier` (string, required): The type of subscription. Possible values are: * 1000 — Tier 1 * 2000 — Tier 2 * 3000 — Tier 3 Values: "1000", "2000", "3000"

Error codes: 400, 401, 404
