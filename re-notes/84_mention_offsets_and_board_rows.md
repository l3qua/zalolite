# Tagged names from Zalo's offsets; notice cards reach the UI

Date: 2026-12-01. No request parameters, signing or protocol IDs changed.

## Problem

- A tag such as `@Phuong` in a message looked like plain text. On the "Xanh nhạt" and "Xám" outgoing
  bubbles the tag used the bubble's own text colour. The UI also guessed tags with a pattern
  (`@` followed by capitalised words), so lower-case names were missed.
- In 0.0.22, `message_dto` passed only `contact`, `call` and poll cards to the UI. The `board` cards
  from re-notes/82 were dropped, so Zalo notices still showed only their title.

## Evidence

- A Zalo message carries `mentions: [{uid, pos, len, type}]`. `pos` and `len` count UTF-16 units of the
  text, and `uid` is -1 for "@All". These are the same fields Zalolite sends in `mentionInfo`
  (re-notes/73). Quoted messages in the local store show the same shape inside `attach`.
- The store kept no top-level `mentions` before this change, so older rows gain tags only when the
  message is read from the server again.

## Change

- `chat::wire_mentions` reads `mentions` as an array or as a JSON string. `ChatMessage.mentions` keeps
  the tags, the store saves them, and the merge fills them into older copies. A sent tagged message
  keeps its own tags.
- `MessageDto.mentions` sends them to the UI. `card` now also passes `kind: board`.
- `MessageTypography.withMentions` marks the exact tagged text. A tag whose text does not start with
  "@" at its offset is skipped. With no usable offsets the old name pattern still applies. A click
  opens the member by ID.
- Tags use the accent colour on incoming, "Xanh nhạt" and "Xám" bubbles. On "Xanh dịu" and "Màu hệ
  thống" they use white with a soft highlight.

## Tests

- `chat::rich_card_tests::wire_mentions_read_arrays_and_strings`
- `native_core::tests::message_rows_carry_board_cards_and_tags`
- `MentionTests` (Swift): offsets, fallback, bubble colours

## Not verified

- A live tagged message has not been checked with the offsets in the app.
- The place of `mentions` in photo-with-caption messages is assumed to be the same top-level field.
