# Voice notes labelled as voice, not as files

Date: 2026-12-03. No request parameters, signing or protocol IDs changed.

## Problem

A voice note recorded with Zalo's microphone button showed in the conversation list as
`[Tập tin] 704ed36643bba1e5f8aa.aac`, the same as a file. In the chat, any audio file on `zdn.vn`
(`.aac`, `.m4a`, …) was drawn as a voice bubble, so an audio file sent with the file button looked
like a voice note.

## Evidence

- Local store: every voice note row has `msg_type = chat.text`, text `[Tập tin] <hash>.aac`,
  `link_src = "Tập tin Zalo"` and a `link_url` on `f2-voice-aac-dl.zdn.vn`.
- The parser's file branch named the attachment after its file name; nothing set the voice label.

## Change

- `chat::is_voice_url`: a URL whose host contains `voice` and ends with `zdn.vn`.
- `parse_chat_message` sets the text to `[Tin nhắn thoại]` for `chat.voice` or a voice-host link.
  The store relabels older `[Tập tin]` rows with a voice-host link when it loads them.
- `message_dto` still sends a voice note's link as `file_url`, so the player keeps working.
- `RichMedia.voiceURL` (Swift) treats only voice hosts as voice. Audio on the file hosts is a file card.

## Tests

- `chat::send_identity_tests::voice_notes_are_labelled_as_voice_not_files`

## Not verified

- An audio file sent with the file button was not checked live; its host is assumed to be a file
  host without `voice`.
- Swift unit tests were not run: Xcode is not installed on this Mac, only the Command Line Tools.
