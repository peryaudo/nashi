<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/TypeIndex

Types of UIKit that another area names but no item has transcribed (ADR-0131, Decision 1). Each
type entry has `"membersTranscribed": false`.

Read 2026-12-22.

- `NSTextBlock`, <https://developer.apple.com/documentation/uikit/nstextblock>: a class giving size,
  spacing and appearance to a block of text; the element type of `NSParagraphStyle.textBlocks`.
- `NSTextList`, <https://developer.apple.com/documentation/uikit/nstextlist>: a class for one list in
  text; the element type of `NSParagraphStyle.textLists`.

Only `init()` of each is declared, trapping. Nothing about their behavior is specified here.
