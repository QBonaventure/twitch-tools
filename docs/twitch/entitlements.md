## GET https://api.twitch.tv/helix/entitlements/drops

Gets an organization’s list of entitlements that have been granted to a game, a user, or both. **NOTE:** Entitlements returned in the response body data are not guaranteed to be sorted by any field returned by the API. To retrieve **CLAIMED** or **FULFILLED** entitlements, use the `fulfillment_status` query parameter to filter results. To retrieve entitlements for a specific game, use the `game_id` query parameter to filter results. The following table identifies the request parameters that you may specify based on the type of access token used. | Access token type | Parameter | Description | | - | - | - | | App | None | If you don’t specify request parameters, the request returns all entitlements that your organization owns. | | App | user_id | The request returns all entitlements for any game that the organization granted to the specified user. | | App | user_id, game_id | The request returns all entitlements that the specified game granted to the specified user. | | App | game_id | The request returns all entitlements that the specified game granted to all entitled users. | | User | None | If you don’t specify request parameters, the request returns all entitlements for any game that the organization granted to the user identified in the access token. | | User | user_id | Invalid. | | User | user_id, game_id | Invalid. | | User | game_id | The request returns all entitlements that the specified game granted to the user identified in the access token. | __Authorization:__ Requires an app access token or user access token. The Client ID associated with the access token must be owned by a user who is a member of the organization that holds ownership of the game.

### Parameters
- `id` in `query` (array of string): An ID that identifies the entitlement to get. Include this parameter for each entitlement you want to get. For example, `id=1234&id=5678`. You may specify a maximum of 100 IDs.
- `user_id` in `query` (string): An ID that identifies a user that was granted entitlements.
- `game_id` in `query` (string): An ID that identifies a game that offered entitlements.
- `fulfillment_status` in `query` (string): The entitlement’s fulfillment status. Used to filter the list to only those with the specified status. Possible values are: * CLAIMED * FULFILLED Values: "CLAIMED", "FULFILLED"
- `after` in `query` (string): The cursor used to get the next page of results. The **Pagination** object in the response contains the cursor’s value. Read More
- `first` in `query` (integer): The maximum number of entitlements to return per page in the response. The minimum page size is 1 entitlement per page and the maximum is 1000\. The default is 20.

### Response 200
- `data` (array of object, required): The list of entitlements.
  - `id` (string, required): An ID that identifies the entitlement.
  - `benefit_id` (string, required): An ID that identifies the benefit (reward).
  - `timestamp` (string, required): The UTC date and time (in RFC3339 format) of when the entitlement was granted.
  - `user_id` (string, required): An ID that identifies the user who was granted the entitlement.
  - `game_id` (string, required): An ID that identifies the game the user was playing when the reward was entitled.
  - `fulfillment_status` (string, required): The entitlement’s fulfillment status. Possible values are: * CLAIMED * FULFILLED Values: "CLAIMED", "FULFILLED"
  - `last_updated` (string, required): The UTC date and time (in RFC3339 format) of when the entitlement was last updated.
- `pagination` (object): The information used to page through the list of results. The object is empty if there are no more pages left to page through. Read More
  - `cursor` (string): The cursor used to get the next page of results. Set the request’s _after_ query parameter to this value to page forward through the results.

Error codes: 400, 401, 403, 500

## PATCH https://api.twitch.tv/helix/entitlements/drops

Updates the Drop entitlement’s fulfillment status. The following table identifies which entitlements are updated based on the type of access token used. | Access token type | Data that’s updated | | - | - | | App | Updates all entitlements with benefits owned by the organization in the access token. | | User | Updates all entitlements owned by the user in the access token and where the benefits are owned by the organization in the access token. | __Authorization:__ Requires an app access token or user access token. The Client ID associated with the access token must be owned by a user who is a member of the organization that holds ownership of the game.

### Request body
- `entitlement_ids` (array of string): A list of IDs that identify the entitlements to update. You may specify a maximum of 100 IDs.
- `fulfillment_status` (string): The fulfillment status to set the entitlements to. Possible values are: * CLAIMED — The user claimed the benefit. * FULFILLED — The developer granted the benefit that the user claimed. Values: "CLAIMED", "FULFILLED"

### Response 200
- `data` (array of object, required): A list that indicates which entitlements were successfully updated and those that weren’t.
  - `status` (string, required): A string that indicates whether the status of the entitlements in the `ids` field were successfully updated. Possible values are: * INVALID_ID — The entitlement IDs in the `ids` field are not valid. * NOT_FOUND — The entitlement IDs in the `ids` field were not found. * SUCCESS — The status of the entitlements in the `ids` field were successfully updated. * UNAUTHORIZED — The user or organization identified by the user access token is not authorized to update the entitlements. * UPDATE_FAILED — The update failed. These are considered transient errors and the request should be retried later. Values: "INVALID_ID", "NOT_FOUND", "SUCCESS", "UNAUTHORIZED", "UPDATE_FAILED"
  - `ids` (array of string, required): The list of entitlements that the status in the `status` field applies to.

Error codes: 400, 401, 500
