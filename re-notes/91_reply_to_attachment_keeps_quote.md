# A reply to a photo keeps its quote

Date: 2026-12-08. No request parameters, signing or protocol IDs changed.

## Problem

"nàiii" (08:18), a reply to a photo, showed the quote "Lê Dũng Bá / [Hình ảnh]" on the phone, but
in Zalolite it looked like a plain message.

## Evidence

- The stored row has `reply_to_id` and `reply_to_sender` set, and `reply_to_text` empty.
- A quoted photo has no `msg` text; Zalo PC builds the quote from the quote's `attach` (thumb,
  title) by `cliMsgType`. The native rows draw a quote only when `reply_to_text` is non-empty.

## Change

- `parse_chat_message`: an empty quote text falls back to `quoted_attachment_label`, which reads
  `attach` and returns "[Hình ảnh]", "[Video]", "[Tin nhắn thoại]" or "[Tập tin] <title>".
- `message_dto`: a reply saved earlier with an empty quote is sent with "[Tin nhắn]", so the
  quote still shows and can be clicked to jump to the original.

## Tests

- `chat::send_identity_tests::a_reply_to_a_photo_keeps_its_quote`

## Not verified

- The exact `attach` shape of every quoted type; only photos were checked against Zalo PC code.
