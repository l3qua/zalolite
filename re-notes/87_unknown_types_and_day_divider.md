# Unsupported message types; time in the day divider

Date: 2026-12-04. No request parameters, signing or protocol IDs changed.

## Problem

- A live location ("Đang chia sẻ hành trình") sent from Zalo on the phone at 11:34 did not appear in
  Zalolite. The local store has no row between the 11:15 and 11:35 messages of that chat.
- The day divider "Hôm nay" appeared between two messages of the same day.

## Evidence

- Zalo PC (`app.asar`) has no live-location message type and no "hành trình" text. Its msgType map
  lists webchat, chat.photo, chat.sticker, chat.gif, chat.voice, chat.video.msg, chat.location.new,
  chat.doodle, chat.recommended, share.file, chat.undo, chat.delete.everyone, chat.list.action,
  chat.ecard, group.poll and chat.todo.
- The local store and the worker logs have no trace of the 11:34 message, so it is not known
  whether Zalo sent it to this client at all.
- `TranscriptLayout.rows` draws the divider after a gap of 15 minutes on the same day, but the
  divider showed only the day name.

## Change

- `parse_chat_message`: a type outside the known list gets the text
  "[Tin nhắn chưa hỗ trợ, xem trên điện thoại]" when it has no text of its own, and is written
  once per type to `message_types.log` with its content field names only (no values).
- `RowText.day`: the divider reads like Zalo, e.g. "11:35 Hôm nay".

## Tests

- `chat::send_identity_tests::unknown_message_types_say_they_are_unsupported`

## Not verified

- Whether a live location reaches this client. If it does, `message_types.log` will name its type.
