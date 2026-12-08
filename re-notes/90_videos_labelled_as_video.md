# Videos are labelled "[Video]", not as files

Date: 2026-12-07. No request parameters, signing or protocol IDs changed.

## Problem

A video sent at 15:13 in a group showed as "[Tập tin] 2aObo…" in the chat list and as a file in
the chat.

## Evidence

- The stored row: `chat.text`, text "[Tập tin] <name without extension>", `link_src` "Tập tin
  Zalo", `link_url` on a `video-stal-12.<domain>` host, `link_thumb` on the photo CDN.
- The message reached the file branch of `parse_chat_message`, which names every attachment
  "[Tập tin] <title>". The native frontend already treats `video-*` hosts as videos
  (`MediaCards.swift`), but the label and `msg_type` said file.

## Change

- `chat::is_video_url`: the first host label is `video` or starts with `video-`.
- `parse_chat_message`: a `chat.video.msg` / `chat.video` message, or any attachment on a video
  host, gets `link_src` "Video Zalo" and the text "[Video]" (a caption is kept).
- The store loader relabels older "[Tập tin]" rows on video hosts; `message_dto` sends them as
  `chat.video.msg`.

## Tests

- `chat::send_identity_tests::videos_on_zalo_video_hosts_are_labelled_as_video_not_files`

## Not verified

- Playback of this video in the app after the change.
