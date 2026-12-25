## GET https://api.twitch.tv/helix/guest_star/channel_settings

BETA Gets the channel settings for configuration of the Guest Star feature for a particular host. __Authorization:__ * Query parameter `moderator_id` must match the `user_id` in the User-Access token * Requires OAuth Scope: `channel:read:guest_star`, `channel:manage:guest_star`, `moderator:read:guest_star` or `moderator:manage:guest_star`

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster you want to get guest star settings for.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the user ID in the user access token.

### Response 200
- `is_moderator_send_live_enabled` (boolean, required): Flag determining if Guest Star moderators have access to control whether a guest is live once assigned to a slot.
- `slot_count` (integer, required): Number of slots the Guest Star call interface will allow the host to add to a call. Required to be between 1 and 6.
- `is_browser_source_audio_enabled` (boolean, required): Flag determining if Browser Sources subscribed to sessions on this channel should output audio
- `group_layout` (string, required): This setting determines how the guests within a session should be laid out within the browser source. Can be one of the following values: * `TILED_LAYOUT`: All live guests are tiled within the browser source with the same size. * `SCREENSHARE_LAYOUT`: All live guests are tiled within the browser source with the same size. If there is an active screen share, it is sized larger than the other guests. Values: "TILED_LAYOUT", "SCREENSHARE_LAYOUT"
- `browser_source_token` (string, required): View only token to generate browser source URLs

Error codes: 400, 403

## PUT https://api.twitch.tv/helix/guest_star/channel_settings

BETA Mutates the channel settings for configuration of the Guest Star feature for a particular host. __Authorization:__ * Query parameter `broadcaster_id` must match the `user_id` in the User-Access token * Requires OAuth Scope: `channel:manage:guest_star`

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster you want to update Guest Star settings for.

### Request body
- `is_moderator_send_live_enabled` (boolean): Flag determining if Guest Star moderators have access to control whether a guest is live once assigned to a slot.
- `slot_count` (integer): Number of slots the Guest Star call interface will allow the host to add to a call. Required to be between 1 and 6.
- `is_browser_source_audio_enabled` (boolean): Flag determining if Browser Sources subscribed to sessions on this channel should output audio
- `group_layout` (string): This setting determines how the guests within a session should be laid out within the browser source. Can be one of the following values: * `TILED_LAYOUT`: All live guests are tiled within the browser source with the same size. * `SCREENSHARE_LAYOUT`: All live guests are tiled within the browser source with the same size. If there is an active screen share, it is sized larger than the other guests. * `HORIZONTAL_LAYOUT`: All live guests are arranged in a horizontal bar within the browser source * `VERTICAL_LAYOUT`: All live guests are arranged in a vertical bar within the browser source Values: "TILED_LAYOUT", "SCREENSHARE_LAYOUT", "HORIZONTAL_LAYOUT", "VERTICAL_LAYOUT"
- `regenerate_browser_sources` (boolean): Flag determining if Guest Star should regenerate the auth token associated with the channel’s browser sources. Providing a true value for this will immediately invalidate all browser sources previously configured in your streaming software.

### Response 204

Error codes: 400

## GET https://api.twitch.tv/helix/guest_star/session

BETA Gets information about an ongoing Guest Star session for a particular channel. __Authorization:__ * Requires OAuth Scope: `channel:read:guest_star`, `channel:manage:guest_star`, `moderator:read:guest_star` or `moderator:manage:guest_star` * Guests must be either invited or assigned a slot within the session

### Parameters
- `broadcaster_id` in `query` (string, required): ID for the user hosting the Guest Star session.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the user ID in the user access token.

### Response 200
- `data` (array of object, required): Summary of the session details
  - `id` (string, required): ID uniquely representing the Guest Star session.
  - `guests` (array of object, required): List of guests currently interacting with the Guest Star session.
    - `slot_id` (string, required): ID representing this guest’s slot assignment. * Host is always in slot "0" * Guests are assigned the following consecutive IDs (e.g, "1", "2", "3", etc) * Screen Share is represented as a special guest with the ID "SCREENSHARE" * The identifier here matches the ID referenced in browser source links used in broadcasting software.
    - `is_live` (boolean, required): Flag determining whether or not the guest is visible in the browser source in the host’s streaming software.
    - `user_id` (string, required): User ID of the guest assigned to this slot.
    - `user_display_name` (string, required): Display name of the guest assigned to this slot.
    - `user_login` (string, required): Login of the guest assigned to this slot.
    - `volume` (integer, required): Value from 0 to 100 representing the host’s volume setting for this guest.
    - `assigned_at` (string, required): Timestamp when this guest was assigned a slot in the session.
    - `audio_settings` (object, required): Information about the guest’s audio settings
      - `is_host_enabled` (boolean, required): Flag determining whether the host is allowing the guest’s audio to be seen or heard within the session.
      - `is_guest_enabled` (boolean, required): Flag determining whether the guest is allowing their audio to be transmitted to the session.
      - `is_available` (boolean, required): Flag determining whether the guest has an appropriate audio device available to be transmitted to the session.
    - `video_settings` (object, required): Information about the guest’s video settings
      - `is_host_enabled` (boolean, required): Flag determining whether the host is allowing the guest’s video to be seen or heard within the session.
      - `is_guest_enabled` (boolean, required): Flag determining whether the guest is allowing their video to be transmitted to the session.
      - `is_available` (boolean, required): Flag determining whether the guest has an appropriate video device available to be transmitted to the session.

Error codes: 400, 401

## POST https://api.twitch.tv/helix/guest_star/session

BETA Programmatically creates a Guest Star session on behalf of the broadcaster. Requires the broadcaster to be present in the call interface, or the call will be ended automatically. __Authorization:__ * Query parameter `broadcaster_id` must match the `user_id` in the User-Access token * Requires OAuth Scope: `channel:manage:guest_star`

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster you want to create a Guest Star session for. Provided `broadcaster_id` must match the `user_id` in the auth token.

### Response 200
- `data` (array of object, required): Summary of the session details.
  - `id` (string, required): ID uniquely representing the Guest Star session.
  - `guests` (array of object, required): List of guests currently interacting with the Guest Star session.
    - `slot_id` (string, required): ID representing this guest’s slot assignment. * Host is always in slot "0" * Guests are assigned the following consecutive IDs (e.g, "1", "2", "3", etc) * Screen Share is represented as a special guest with the ID "SCREENSHARE" * The identifier here matches the ID referenced in browser source links used in broadcasting software.
    - `is_live` (boolean, required): Flag determining whether or not the guest is visible in the browser source in the host’s streaming software.
    - `user_id` (string, required): User ID of the guest assigned to this slot.
    - `user_display_name` (string, required): Display name of the guest assigned to this slot.
    - `user_login` (string, required): Login of the guest assigned to this slot.
    - `volume` (integer, required): Value from 0 to 100 representing the host’s volume setting for this guest.
    - `assigned_at` (string, required): Timestamp when this guest was assigned a slot in the session.
    - `audio_settings` (object, required): Information about the guest’s audio settings
      - `is_host_enabled` (boolean, required): Flag determining whether the host is allowing the guest’s audio to be seen or heard within the session.
      - `is_guest_enabled` (boolean, required): Flag determining whether the guest is allowing their audio to be transmitted to the session.
      - `is_available` (boolean, required): Flag determining whether the guest has an appropriate audio device available to be transmitted to the session.
    - `video_settings` (object, required): Information about the guest’s video settings
      - `is_host_enabled` (boolean, required): Flag determining whether the host is allowing the guest’s video to be seen or heard within the session.
      - `is_guest_enabled` (boolean, required): Flag determining whether the guest is allowing their video to be transmitted to the session.
      - `is_available` (boolean, required): Flag determining whether the guest has an appropriate video device available to be transmitted to the session.

Error codes: 400, 401, 403, 409

## DELETE https://api.twitch.tv/helix/guest_star/session

BETA Programmatically ends a Guest Star session on behalf of the broadcaster. Performs the same action as if the host clicked the “End Call” button in the Guest Star UI. __Authorization:__ * Query parameter `broadcaster_id` must match the `user_id` in the User-Access token * Requires OAuth Scope: `channel:manage:guest_star`

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster you want to end a Guest Star session for. Provided `broadcaster_id` must match the `user_id` in the auth token.
- `session_id` in `query` (string, required): ID for the session to end on behalf of the broadcaster.

### Response 200
- `data` (array of object, required): Summary of the session details when the session was ended.
  - `id` (string, required): ID uniquely representing the Guest Star session.
  - `guests` (array of object, required): List of guests currently interacting with the Guest Star session.
    - `slot_id` (string, required): ID representing this guest’s slot assignment. * Host is always in slot "0" * Guests are assigned the following consecutive IDs (e.g, "1", "2", "3", etc) * Screen Share is represented as a special guest with the ID "SCREENSHARE" * The identifier here matches the ID referenced in browser source links used in broadcasting software.
    - `is_live` (boolean, required): Flag determining whether or not the guest is visible in the browser source in the host’s streaming software.
    - `user_id` (string, required): User ID of the guest assigned to this slot.
    - `user_display_name` (string, required): Display name of the guest assigned to this slot.
    - `user_login` (string, required): Login of the guest assigned to this slot.
    - `volume` (integer, required): Value from 0 to 100 representing the host’s volume setting for this guest.
    - `assigned_at` (string, required): Timestamp when this guest was assigned a slot in the session.
    - `audio_settings` (object, required): Information about the guest’s audio settings
      - `is_host_enabled` (boolean, required): Flag determining whether the host is allowing the guest’s audio to be seen or heard within the session.
      - `is_guest_enabled` (boolean, required): Flag determining whether the guest is allowing their audio to be transmitted to the session.
      - `is_available` (boolean, required): Flag determining whether the guest has an appropriate audio device available to be transmitted to the session.
    - `video_settings` (object, required): Information about the guest’s video settings
      - `is_host_enabled` (boolean, required): Flag determining whether the host is allowing the guest’s video to be seen or heard within the session.
      - `is_guest_enabled` (boolean, required): Flag determining whether the guest is allowing their video to be transmitted to the session.
      - `is_available` (boolean, required): Flag determining whether the guest has an appropriate video device available to be transmitted to the session.

Error codes: 400, 403

## GET https://api.twitch.tv/helix/guest_star/invites

BETA Provides the caller with a list of pending invites to a Guest Star session, including the invitee’s ready status while joining the waiting room. __Authorization:__ * Query parameter `broadcaster_id` must match the `user_id` in the User-Access token * Requires OAuth Scope: `channel:read:guest_star`, `channel:manage:guest_star`, `moderator:read:guest_star` or `moderator:manage:guest_star`

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster running the Guest Star session.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the `user_id` in the user access token.
- `session_id` in `query` (string, required): The session ID to query for invite status.

### Response 200
- `data` (array of object, required): A list of invite objects describing the invited user as well as their ready status.
  - `user_id` (string, required): Twitch User ID corresponding to the invited guest
  - `invited_at` (string, required): Timestamp when this user was invited to the session.
  - `status` (string, required): Status representing the invited user’s join state. Can be one of the following: * `INVITED`: The user has been invited to the session but has not acknowledged it. * `ACCEPTED`: The invited user has acknowledged the invite and joined the waiting room, but may still be setting up their media devices or otherwise preparing to join the call. * `READY`: The invited user has signaled they are ready to join the call from the waiting room.
  - `is_video_enabled` (boolean, required): Flag signaling that the invited user has chosen to disable their local video device. The user has hidden themselves, but they may choose to reveal their video feed upon joining the session.
  - `is_audio_enabled` (boolean, required): Flag signaling that the invited user has chosen to disable their local audio device. The user has muted themselves, but they may choose to unmute their audio feed upon joining the session.
  - `is_video_available` (boolean, required): Flag signaling that the invited user has a video device available for sharing.
  - `is_audio_available` (boolean, required): Flag signaling that the invited user has an audio device available for sharing.

Error codes: 400, 403, 404

## POST https://api.twitch.tv/helix/guest_star/invites

BETA Sends an invite to a specified guest on behalf of the broadcaster for a Guest Star session in progress. __Authorization:__ * Query parameter `moderator_id` must match the `user_id` in the User-Access token * Requires OAuth Scope: `channel:manage:guest_star` or `moderator:manage:guest_star`

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster running the Guest Star session.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the `user_id` in the user access token.
- `session_id` in `query` (string, required): The session ID for the invite to be sent on behalf of the broadcaster.
- `guest_id` in `query` (string, required): Twitch User ID for the guest to invite to the Guest Star session.

### Response 204

Error codes: 400, 403

## DELETE https://api.twitch.tv/helix/guest_star/invites

BETA Revokes a previously sent invite for a Guest Star session. __Authorization:__ * Query parameter `moderator_id` must match the `user_id` in the User-Access token * Requires OAuth Scope: `channel:manage:guest_star` or `moderator:manage:guest_star`

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster running the Guest Star session.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the `user_id` in the user access token.
- `session_id` in `query` (string, required): The ID of the session for the invite to be revoked on behalf of the broadcaster.
- `guest_id` in `query` (string, required): Twitch User ID for the guest to revoke the Guest Star session invite from.

### Response 204

Error codes: 400, 403, 404

## POST https://api.twitch.tv/helix/guest_star/slot

BETA Allows a previously invited user to be assigned a slot within the active Guest Star session, once that guest has indicated they are ready to join. __Authorization:__ * Query parameter `moderator_id` must match the `user_id` in the User-Access token * Requires OAuth Scope: `channel:manage:guest_star` or `moderator:manage:guest_star`

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster running the Guest Star session.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the `user_id` in the user access token.
- `session_id` in `query` (string, required): The ID of the Guest Star session in which to assign the slot.
- `guest_id` in `query` (string, required): The Twitch User ID corresponding to the guest to assign a slot in the session. This user must already have an invite to this session, and have indicated that they are ready to join.
- `slot_id` in `query` (string, required): The slot assignment to give to the user. Must be a numeric identifier between “1” and “N” where N is the max number of slots for the session. Max number of slots allowed for the session is reported by Get Channel Guest Star Settings.

### Response 204

Error codes: 400, 401, 403

## PATCH https://api.twitch.tv/helix/guest_star/slot

BETA Allows a user to update the assigned slot for a particular user within the active Guest Star session. __Authorization:__ * Query parameter `moderator_id` must match the `user_id` in the User-Access token * Requires OAuth Scope: `channel:manage:guest_star` or `moderator:manage:guest_star`

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster running the Guest Star session.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the `user_id` in the user access token.
- `session_id` in `query` (string, required): The ID of the Guest Star session in which to update slot settings.
- `source_slot_id` in `query` (string, required): The slot assignment previously assigned to a user.
- `destination_slot_id` in `query` (string): The slot to move this user assignment to. If the destination slot is occupied, the user assigned will be swapped into `source_slot_id`.

### Response 204

Error codes: 400

## DELETE https://api.twitch.tv/helix/guest_star/slot

BETA Allows a caller to remove a slot assignment from a user participating in an active Guest Star session. This revokes their access to the session immediately and disables their access to publish or subscribe to media within the session. __Authorization:__ * Query parameter `moderator_id` must match the `user_id` in the User-Access token * Requires OAuth Scope: `channel:manage:guest_star` or `moderator:manage:guest_star`

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster running the Guest Star session.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the user ID in the user access token.
- `session_id` in `query` (string, required): The ID of the Guest Star session in which to remove the slot assignment.
- `guest_id` in `query` (string, required): The Twitch User ID corresponding to the guest to remove from the session.
- `slot_id` in `query` (string, required): The slot ID representing the slot assignment to remove from the session.
- `should_reinvite_guest` in `query` (string): Flag signaling that the guest should be reinvited to the session, sending them back to the invite queue.

### Response 204

Error codes: 400, 403, 404

## PATCH https://api.twitch.tv/helix/guest_star/slot_settings

BETA Allows a user to update slot settings for a particular guest within a Guest Star session, such as allowing the user to share audio or video within the call as a host. These settings will be broadcasted to all subscribers which control their view of the guest in that slot. One or more of the optional parameters to this API can be specified at any time. __Authorization:__ * Query parameter `moderator_id` must match the `user_id` in the User-Access token * Requires OAuth Scope: `channel:manage:guest_star` or `moderator:manage:guest_star`

### Parameters
- `broadcaster_id` in `query` (string, required): The ID of the broadcaster running the Guest Star session.
- `moderator_id` in `query` (string, required): The ID of the broadcaster or a user that has permission to moderate the broadcaster’s chat room. This ID must match the user ID in the user access token.
- `session_id` in `query` (string, required): The ID of the Guest Star session in which to update a slot’s settings.
- `slot_id` in `query` (string, required): The slot assignment that has previously been assigned to a user.
- `is_audio_enabled` in `query` (boolean): Flag indicating whether the slot is allowed to share their audio with the rest of the session. If false, the slot will be muted in any views containing the slot.
- `is_video_enabled` in `query` (boolean): Flag indicating whether the slot is allowed to share their video with the rest of the session. If false, the slot will have no video shared in any views containing the slot.
- `is_live` in `query` (boolean): Flag indicating whether the user assigned to this slot is visible/can be heard from any public subscriptions. Generally, this determines whether or not the slot is enabled in any broadcasting software integrations.
- `volume` in `query` (integer): Value from 0-100 that controls the audio volume for shared views containing the slot.

### Response 204

Error codes: 400, 403
