## GET https://api.twitch.tv/helix/predictions

Gets a list of Channel Points Predictions that the broadcaster created. __Authorization:__ Requires a user access token that includes the **channel:read:predictions** or **channel:manage:predictions** scope.

Scopes listed: channel:manage:predictions, channel:read:predictions

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster whose predictions you want to get. This ID must match the user ID in the user access token.
- `id` in `query` (array of string): The ID of the prediction to get. To specify more than one ID, include this parameter for each prediction you want to get. For example, `id=1234&id=5678`. You may specify a maximum of 25 IDs. The endpoint ignores duplicate IDs and those not owned by the broadcaster.
- `first` in `query` (string): The maximum number of items to return per page in the response. The minimum page size is 1 item per page and the maximum is 25 items per page. The default is 20.
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More

### Response 200
- `data` (array of object, required): The broadcaster’s list of Channel Points Predictions. The list is sorted in descending ordered by when the prediction began (the most recent prediction is first). The list is empty if the broadcaster hasn’t created predictions.
  - `id` (string, required): An ID that identifies this prediction.
  - `broadcaster_id` (string, required): An ID that identifies the broadcaster that created the prediction.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `title` (string, required): The question that the prediction asks. For example, _Will I finish this entire pizza?_
  - `winning_outcome_id` (string, required): The ID of the winning outcome. Is **null** unless `status` is RESOLVED.
  - `outcomes` (array of object, required): The list of possible outcomes for the prediction.
    - `id` (string, required): An ID that identifies this outcome.
    - `title` (string, required): The outcome’s text.
    - `users` (integer, required): The number of unique viewers that chose this outcome.
    - `channel_points` (integer, required): The number of Channel Points spent by viewers on this outcome.
    - `top_predictors` (array of object, required): A list of viewers who were the top predictors; otherwise, **null** if none.
      - `user_id` (string, required): An ID that identifies the viewer.
      - `user_name` (string, required): The viewer’s display name.
      - `user_login` (string, required): The viewer’s login name.
      - `channel_points_used` (integer, required): The number of Channel Points the viewer spent.
      - `channel_points_won` (integer, required): The number of Channel Points distributed to the viewer.
    - `color` (string, required): The color that visually identifies this outcome in the UX. Possible values are: * BLUE * PINK If the number of outcomes is two, the color is BLUE for the first outcome and PINK for the second outcome. If there are more than two outcomes, the color is BLUE for all outcomes. Values: "BLUE", "PINK"
  - `prediction_window` (integer, required): The length of time (in seconds) that the prediction will run for.
  - `status` (string, required): The prediction’s status. Valid values are: * ACTIVE — The Prediction is running and viewers can make predictions. * CANCELED — The broadcaster canceled the Prediction and refunded the Channel Points to the participants. * LOCKED — The broadcaster locked the Prediction, which means viewers can no longer make predictions. * RESOLVED — The winning outcome was determined and the Channel Points were distributed to the viewers who predicted the correct outcome. Values: "ACTIVE", "CANCELED", "LOCKED", "RESOLVED"
  - `created_at` (string, required): The UTC date and time of when the Prediction began.
  - `ended_at` (string, required): The UTC date and time of when the Prediction ended. If `status` is ACTIVE, this is set to **null**.
  - `locked_at` (string, required): The UTC date and time of when the Prediction was locked. If `status` is not LOCKED, this is set to **null**.
- `pagination` (object): Contains the information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Use the cursor to set the request’s _after_ query parameter.

Error codes: 400, 401

## POST https://api.twitch.tv/helix/predictions

Creates a Channel Points Prediction. With a Channel Points Prediction, the broadcaster poses a question and viewers try to predict the outcome. The prediction runs as soon as it’s created. The broadcaster may run only one prediction at a time. __Authorization:__ Requires a user access token that includes the **channel:manage:predictions** scope.

Scopes listed: channel:manage:predictions

### Request body
- `broadcaster_id` (string, required): The ID of the broadcaster that’s running the prediction. This ID must match the user ID in the user access token.
- `title` (string, required): The question that the broadcaster is asking. For example, _Will I finish this entire pizza?_ The title is limited to a maximum of 45 characters.
- `outcomes` (array of object, required): The list of possible outcomes that the viewers may choose from. The list must contain a minimum of 2 choices and up to a maximum of 10 choices.
  - `title` (string, required): The text of one of the outcomes that the viewer may select. The title is limited to a maximum of 25 characters.
- `prediction_window` (integer, required): The length of time (in seconds) that the prediction will run for. The minimum is 30 seconds and the maximum is 1800 seconds (30 minutes).

### Response 200
- `data` (array of object, required): A list that contains the single prediction that you created.
  - `id` (string, required): An ID that identifies this prediction.
  - `broadcaster_id` (string, required): An ID that identifies the broadcaster that created the prediction.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `title` (string, required): The question that the prediction asks. For example, _Will I finish this entire pizza?_
  - `winning_outcome_id` (string, required): The ID of the winning outcome. Is **null** unless `status` is RESOLVED.
  - `outcomes` (array of object, required): The list of possible outcomes for the prediction.
    - `id` (string, required): An ID that identifies this outcome.
    - `title` (string, required): The outcome’s text.
    - `users` (integer, required): The number of unique viewers that chose this outcome.
    - `channel_points` (integer, required): The number of Channel Points spent by viewers on this outcome.
    - `top_predictors` (array of object, required): A list of viewers who were the top predictors; otherwise, **null** if none.
      - `user_id` (string, required): An ID that identifies the viewer.
      - `user_name` (string, required): The viewer’s display name.
      - `user_login` (string, required): The viewer’s login name.
      - `channel_points_used` (integer, required): The number of Channel Points the viewer spent.
      - `channel_points_won` (integer, required): The number of Channel Points distributed to the viewer.
    - `color` (string, required): The color that visually identifies this outcome in the UX. Possible values are: * BLUE * PINK If the number of outcomes is two, the color is BLUE for the first outcome and PINK for the second outcome. If there are more than two outcomes, the color is BLUE for all outcomes. Values: "BLUE", "PINK"
  - `prediction_window` (integer, required): The length of time (in seconds) that the prediction will run for.
  - `status` (string, required): The prediction’s status. Valid values are: * ACTIVE — The Prediction is running and viewers can make predictions. * CANCELED — The broadcaster canceled the Prediction and refunded the Channel Points to the participants. * LOCKED — The broadcaster locked the Prediction, which means viewers can no longer make predictions. * RESOLVED — The winning outcome was determined and the Channel Points were distributed to the viewers who predicted the correct outcome. Values: "ACTIVE", "CANCELED", "LOCKED", "RESOLVED"
  - `created_at` (string, required): The UTC date and time of when the Prediction began.
  - `ended_at` (string, required): The UTC date and time of when the Prediction ended. If `status` is ACTIVE, this is set to **null**.
  - `locked_at` (string, required): The UTC date and time of when the Prediction was locked. If `status` is not LOCKED, this is set to **null**.

Error codes: 400, 401, 429

## PATCH https://api.twitch.tv/helix/predictions

Locks, resolves, or cancels a Channel Points Prediction. __Authorization:__ Requires a user access token that includes the **channel:manage:predictions** scope.

Scopes listed: channel:manage:predictions

### Request body
- `broadcaster_id` (string, required): The ID of the broadcaster that’s running the prediction. This ID must match the user ID in the user access token.
- `id` (string, required): The ID of the prediction to update.
- `status` (string, required): The status to set the prediction to. Possible case-sensitive values are: * RESOLVED — The winning outcome is determined and the Channel Points are distributed to the viewers who predicted the correct outcome. * CANCELED — The broadcaster is canceling the prediction and sending refunds to the participants. * LOCKED — The broadcaster is locking the prediction, which means viewers may no longer make predictions. The broadcaster can update an active prediction to LOCKED, RESOLVED, or CANCELED; and update a locked prediction to RESOLVED or CANCELED. The broadcaster has up to 24 hours after the prediction window closes to resolve the prediction. If not, Twitch sets the status to CANCELED and returns the points. Values: "RESOLVED", "CANCELED", "LOCKED"
- `winning_outcome_id` (string): The ID of the winning outcome. You must set this parameter if you set `status` to RESOLVED.

### Response 200
- `data` (array of object, required): A list that contains the single prediction that you updated.
  - `id` (string, required): An ID that identifies this prediction.
  - `broadcaster_id` (string, required): An ID that identifies the broadcaster that created the prediction.
  - `broadcaster_name` (string, required): The broadcaster’s display name.
  - `broadcaster_login` (string, required): The broadcaster’s login name.
  - `title` (string, required): The question that the prediction asks. For example, _Will I finish this entire pizza?_
  - `winning_outcome_id` (string, required): The ID of the winning outcome. Is **null** unless `status` is RESOLVED.
  - `outcomes` (array of object, required): The list of possible outcomes for the prediction.
    - `id` (string, required): An ID that identifies this outcome.
    - `title` (string, required): The outcome’s text.
    - `users` (integer, required): The number of unique viewers that chose this outcome.
    - `channel_points` (integer, required): The number of Channel Points spent by viewers on this outcome.
    - `top_predictors` (array of object, required): A list of viewers who were the top predictors; otherwise, **null** if none.
      - `user_id` (string, required): An ID that identifies the viewer.
      - `user_name` (string, required): The viewer’s display name.
      - `user_login` (string, required): The viewer’s login name.
      - `channel_points_used` (integer, required): The number of Channel Points the viewer spent.
      - `channel_points_won` (integer, required): The number of Channel Points distributed to the viewer.
    - `color` (string, required): The color that visually identifies this outcome in the UX. Possible values are: * BLUE * PINK If the number of outcomes is two, the color is BLUE for the first outcome and PINK for the second outcome. If there are more than two outcomes, the color is BLUE for all outcomes. Values: "BLUE", "PINK"
  - `prediction_window` (integer, required): The length of time (in seconds) that the prediction will run for.
  - `status` (string, required): The prediction’s status. Valid values are: * ACTIVE — The Prediction is running and viewers can make predictions. * CANCELED — The broadcaster canceled the Prediction and refunded the Channel Points to the participants. * LOCKED — The broadcaster locked the Prediction, which means viewers can no longer make predictions. * RESOLVED — The winning outcome was determined and the Channel Points were distributed to the viewers who predicted the correct outcome. Values: "ACTIVE", "CANCELED", "LOCKED", "RESOLVED"
  - `created_at` (string, required): The UTC date and time of when the Prediction began.
  - `ended_at` (string, required): The UTC date and time of when the Prediction ended. If `status` is ACTIVE, this is set to **null**.
  - `locked_at` (string, required): The UTC date and time of when the Prediction was locked. If `status` is not LOCKED, this is set to **null**.

Error codes: 400, 401, 404
