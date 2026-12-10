# Stickers synced from the phone show as stickers

Date: 2026-12-09. No request parameters, signing or protocol IDs changed.

## Problem

In a chat synced from the phone, stickers showed as text such as "[^10293,21285^]" and
"[^0,3^]". Three messages at 18:55 on 9 March showed "Loại tin này chưa hiển thị được".

## Evidence

- The second account's store has 1,913 `webchat` rows whose whole text is "[^<a>,<b>^]", and
  11,910 `webchat` rows with empty text. None of them has `raw_json`, so they came from phone sync,
  which stores only the phone's text and type label.
- The first number is the sticker category and the second the sticker ID: "[^0,3^]" is default
  sticker 3, which Zalo draws from `stc-chat.zdn.vn/images/stickers/default/thumb/3.png`, the same
  rule `ChatMessage::sticker_image_url` already uses for category 0.
- The empty rows have no stored type. `mobile_message_label` labels only phone types 3 (photo),
  10 (sticker) and 12 (link); other types without text stay empty.

## Change

- `chat::mobile_sticker_code` parses the code. The store loader turns such a row into a sticker
  message with the text "[Nhãn dán]".
- Phone sync writes the type numbers (and counts) of messages it cannot label to `phone_sync.log`,
  without content, so those types can be mapped from evidence.

## Tests

- `chat::send_identity_tests::phone_sticker_codes_name_the_sticker`

## Not verified

- That every sticker category loads from the sticker endpoint.
- What the three empty 18:55 messages were. The next phone sync will log their type number.
