# A recall by someone else marks the original in place

Date: 2026-12-10. No request parameters, signing or protocol IDs changed; only how an incoming
`chat.undo` is applied.

## Problem

When the other person recalled three messages, Zalo PC showed "Tin nhắn đã được thu hồi" at the
place of each message (15:01). Zalolite added three new recall rows at the bottom (15:03).

## Evidence

- User screenshots of the same chat in Zalo PC and Zalolite.
- The recall arrives as its own message: its own `msgId` and the time of the recall. The recalled
  message is named in its content, `{"globalMsgId", "cliMsgId", "deleteMsg"}` (Zalo web client's
  undo handler). The merge matched nothing by identity, so the recall was pushed as a new row.
- When identity did match, the merge also copied the recall's `ts`, which moves the message down.

## Change

- `chat::recall_targets` reads `globalMsgId` / `cliMsgId` from a `chat.undo` (string or object
  content). `merge_preview_batch` marks the matching messages with `mark_recalled` and adds no row;
  a recall of a message that is not loaded is ignored.
- An identity match with a recall keeps the message's own time.
- `StoredMessage::from` adds `"recalled": true` to the payload so `upsert_message` overwrites the
  stored text of the original.

## Tests

- `a_recall_from_someone_else_marks_the_original_where_it_stands`
- `a_recall_overwrites_the_stored_original`

## Not verified

- A live recall captured after the change. Recall rows already added at the bottom before the
  change stay until the chat is reloaded from Zalo.
