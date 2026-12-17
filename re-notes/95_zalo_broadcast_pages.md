# Zalo broadcasts show their content

Date: 2026-12-16. No request parameters, signing or protocol IDs changed. Adds one read-only host.

## Problem

The "Zalo" system chat showed only a title per message ("✨ Mừng ngày Văn hóa Việt Nam",
"Tin mới từ Zalo ✨"), with no text or picture.

## Evidence

- The saved wire copies (`native_threads.json`) of these messages are `chat.webcontent` with empty
  `title`, `description` and `thumb`. The visible title is `params.customMsg.msg.vi`.
- The body is a "zInstant" HTML page: `params.pcItem.data_url` (desktop layout; `params.item.data_url`
  is the mobile one) on `https://zinst-stc.zadn.vn/static/…?data=html`. It is served as
  `application/octet-stream` without cookies.
- Templates seen: 15543 (Zalo news: `#banner`, `#messages` with `<p>` paragraphs, `#buttons`),
  15597 (official-account promotions: banner in CSS, paragraphs then button labels), 16669
  (community upgrade notice). 14 such messages on the main account.

## Change

- `endpoints::ZINSTANT_STATIC` holds the host.
- `chat::zinstant_page` reads the page address; `parse_chat_message` gives such messages a `board`
  card with `page`. `restore_webcontent_card` rebuilds it for messages saved earlier from their wire
  copy.
- The worker reads each page once per session in the background (1 MB cap, 20 s timeout,
  `PlatformUpdate::Page`), and `zinstant_page_summary` takes the paragraphs (message block only,
  buttons dropped) and the first content picture in the page styles (Zalo design-system icons and
  fonts skipped). `fill_webcontent_page` puts them in the card and marks it `page_loaded`; the card
  is stored with the message.
- The card shows the picture, title and text, and "Xem đầy đủ" opens the page in a window
  (WKWebView, JavaScript off, no stored website data, links open in the browser).

## Tests

- `broadcasts_get_a_card_that_waits_for_their_page`
- `pages_on_other_hosts_are_ignored`
- `a_page_summary_keeps_the_message_and_drops_buttons_and_icons`
- Summary checked by hand against the 14 real pages (text and banner found for all Zalo news pages).

## Not verified

- The card and window in the app with real messages.
- "📢 Thông báo hệ thống Zalo" rows saved by older imports have no wire copy and stay as titles.
