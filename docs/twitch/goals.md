## GET https://api.twitch.tv/helix/goals

Gets the broadcaster’s list of active goals. Use this endpoint to get the current progress of each goal. Instead of polling for the progress of a goal, consider subscribing to receive notifications when a goal makes progress using the channel.goal.progress subscription type. Read More __Authorization:__ Requires a user access token that includes the **channel:read:goals** scope.

Scopes listed: channel:read:goals

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster that created the goals. This ID must match the user ID in the user access token.

### Response 200
- `data` (array of object, required): The list of goals. The list is empty if the broadcaster hasn’t created goals.
  - `id` (string, required): An ID that identifies this goal.
  - `broadcaster_id` (string, required): An ID that identifies the broadcaster that created the goal.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `type` (string, required): The type of goal. Possible values are: * follower — The goal is to increase followers. * subscription — The goal is to increase subscriptions. This type shows the net increase or decrease in tier points associated with the subscriptions. * subscription_count — The goal is to increase subscriptions. This type shows the net increase or decrease in the number of subscriptions. * new_subscription — The goal is to increase subscriptions. This type shows only the net increase in tier points associated with the subscriptions (it does not account for users that unsubscribed since the goal started). * new_subscription_count — The goal is to increase subscriptions. This type shows only the net increase in the number of subscriptions (it does not account for users that unsubscribed since the goal started). * new_bit — The goal is to increase the amount of Bits used on the channel. * new_cheerer — The goal is to increase the amount of unique Cheerers on to Cheer on the channel. Values: "follower", "subscription", "subscription_count", "new_subscription", "new_subscription_count", "new_bit", "new_cheerer"
  - `description` (string, required): A description of the goal. Is an empty string if not specified.
  - `current_amount` (integer, required): The goal’s current value. The goal’s `type` determines how this value is increased or decreased. * If `type` is follower, this field is set to the broadcaster's current number of followers. This number increases with new followers and decreases when users unfollow the broadcaster. * If `type` is subscription, this field is increased and decreased by the points value associated with the subscription tier. For example, if a tier-two subscription is worth 2 points, this field is increased or decreased by 2, not 1. * If `type` is subscription_count, this field is increased by 1 for each new subscription and decreased by 1 for each user that unsubscribes. * If `type` is new_subscription, this field is increased by the points value associated with the subscription tier. For example, if a tier-two subscription is worth 2 points, this field is increased by 2, not 1. * If `type` is new_subscription_count, this field is increased by 1 for each new subscription.
  - `target_amount` (integer, required): The goal’s target value. For example, if the broadcaster has 200 followers before creating the goal, and their goal is to double that number, this field is set to 400.
  - `created_at` (string, required): The UTC date and time (in RFC3339 format) that the broadcaster created the goal.

Error codes: 400, 401
