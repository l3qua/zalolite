# File preview works for files outside the messages held in memory

Date: 2026-12-10. No request parameters, signing or protocol IDs changed.

## Problem

Opening an XLSX file showed "Đang chuẩn bị xem trước…", which never went away, and the error
"Tệp không thuộc nội dung hội thoại đã tải."

## Evidence

- `download_media` only downloads a link that belongs to a message in the worker's in-memory
  threads (`validate_media_url`), so the app cannot be used to fetch arbitrary URLs.
- The transcript can show messages the worker no longer holds in memory: older pages are read from
  the store, and later snapshots replace the in-memory list. Such a file is refused.
- On failure the app showed the error but kept the "preparing preview" note.

## Change

- `validate_media_url` also accepts a link stored on a message in this account's SQLite store
  (`MessageStore::has_media_url`, exact match on `link_url` or `link_thumb`). Other URLs are still
  refused.
- A failed `download_media` clears the pending preview and the note.

## Tests

- `store::tests::stored_file_links_are_found_exactly`

## Not verified

- Which of the two causes applied to this XLSX; the preview was not retried on the real file.
