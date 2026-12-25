## GET https://api.twitch.tv/helix/content_classification_labels

Gets information about Twitch content classification labels. __Authorization:__ Requires an app access token or user access token.

### Parameters
- `locale` in `query` (string): Locale for the Content Classification Labels. You may specify a maximum of 1 locale. Default: `“en-US”` Supported locales: `"bg-BG", "cs-CZ", "da-DK", "da-DK", "de-DE", "el-GR", "en-GB", "en-US", "es-ES", "es-MX", "fi-FI", "fr-FR", "hu-HU", "it-IT", "ja-JP", "ko-KR", "nl-NL", "no-NO", "pl-PL", "pt-BT", "pt-PT", "ro-RO", "ru-RU", "sk-SK", "sv-SE", "th-TH", "tr-TR", "vi-VN", "zh-CN", "zh-TW"`

### Response 200
- `data` (array of object, required): A list that contains information about the available content classification labels.
  - `id` (string, required): Unique identifier for the CCL.
  - `description` (string, required): Localized description of the CCL.
  - `name` (string, required): Localized name of the CCL.

Error codes: 400, 401, 500
