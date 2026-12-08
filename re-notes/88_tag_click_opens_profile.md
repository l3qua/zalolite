# A clicked tag opens the person's profile from its ID

Date: 2026-12-07. No request parameters, signing or protocol IDs changed.

## Question

Does tagging someone notify them like Zalo, and does clicking a tag show that person?

## Findings

- Sending: a tagged group message goes through `/api/group/mention` (command 11198) with
  `mentionInfo`, as Zalo PC's `sendMentionMessage` does (re-notes/73). The stored copy of the
  08:55 message "@Voi Coi …" in AP_HTCN has `mentions: [{pos: 0, len: 8, uid: <19 digits>}]`, the
  shape Zalo PC sends. No send error was logged.
- Clicking: the tag link held only the ID, and the click looked the ID up in the group's member
  list. When that list was not loaded yet, the first click did nothing. A tag for someone who left
  the group never opened.

## Change

- `MessageTypography.withMentions` writes the link as `id=<uid>:<name>`. `taggedPerson` reads it back.
- `AppStore.mentionedMember` opens the profile card from the ID at once, using the member row when
  it is loaded and the tag's name otherwise. The card fetches the profile itself.

## Tests

- `MentionTests.testTagLinksCarryTheIDAndName` and the updated
  `testZaloOffsetsTagNamesTheRegexWouldMiss`. Not run: Xcode is not installed, only the Command
  Line Tools.

## Not verified

- That the tagged person's phone shows a mention notification. Only their phone can show this.
