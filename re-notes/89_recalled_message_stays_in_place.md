# A recalled message stays in the chat as a notice

Date: 2026-12-07. No request parameters, signing or protocol IDs changed.

## Problem

A message recalled from Zalolite vanished from the transcript, while the chat list showed
"Bạn: [Tin nhắn đã thu hồi]". Zalo keeps the message in place as "Tin nhắn đã được thu hồi".

## Evidence

- The store had the recalled row (13:15:35) with the recall text, written when Zalo echoed the
  `chat.undo` for the original message ID.
- `RecallMessage` deleted the row and emitted `message_removed`. The app keeps removed IDs in
  `removedMessageIDs` and filters them from every later snapshot, so the echo was dropped until
  the app restarted.

## Change

- `RecallMessage` now calls `ChatMessage::mark_recalled` (recall text; media, link, card, mentions
  and quote cleared) and `MessageStore::mark_recalled` (text replaced, stored payload dropped). It
  no longer emits `message_removed`. Delete-for-me still removes the message.
- `RowText.styled` draws the recall text as italic "Tin nhắn đã được thu hồi".

## Tests

- `demo_sends_replies_and_recall_update_only_the_selected_thread` now checks that the message stays
  with the recall text and no media.

## Not verified

- A real recall from Zalolite after the change.
