# No friend bar for official accounts; friend undo body

Date: 2026-12-03. Changes the body of `/api/friend/undo` (cmd 11441). Endpoint, signing and cipher
flow are unchanged.

## Problem

The chat with "zBusiness", an official account, showed the friend bar "Đã gửi lời mời kết bạn, đang
chờ đồng ý" with **Thu hồi lời mời**. Pressing it failed with the generic error banner.
`native_errors.log` at 15:38:20: `undo_friend server error 301`.

## Evidence (`/Applications/Zalo.app/Contents/Resources/app.asar`)

- `isOA(e, t = null)`: `profile.type` is a number and `type > 0`. `isOAType(conv)` checks `type >= 1`.
  Zalo PC uses this, not `oaInfo`, to decide that a chat is with an official account.
- `undoFriendRequest(e)` posts `params = encodeAES(JSON.stringify({fid: e}))`, with no `imei`.

## Change

- `native_core::extras::is_official_profile` marks a profile official when `type > 0` (number or
  numeric string), or when `oaInfo` is a non-empty object, or `oa_status` is set. The friend bar is
  hidden for official accounts.
- `chat::undo_friend_request` sends `{fid}` only, like Zalo PC.

## Tests

- `native_core::extras::tests::official_accounts_follow_zalo_pc_type`

## Not verified

- The zBusiness profile was not fetched live, so its `type` value is assumed from Zalo PC's code.
- Whether code 301 came from the extra `imei` or from there being no real pending request to an
  official account is not known.
