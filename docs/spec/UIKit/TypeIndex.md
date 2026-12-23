<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/TypeIndex

Types of UIKit that another area names but no item has transcribed (ADR-0131, Decision 1). Each
type entry has `"membersTranscribed": false`.

Read 2026-12-22.

- `NSTextBlock`, <https://developer.apple.com/documentation/uikit/nstextblock>: a class giving size,
  spacing and appearance to a block of text; the element type of `NSParagraphStyle.textBlocks` on
  other platforms. The oracle's compiler finds no such type on iOS
  (`docs/spec/UIKit/ParagraphStyle.md`), so its entries have no iOS availability.
- `NSTextList`, <https://developer.apple.com/documentation/uikit/nstextlist>: a class for one list in
  text; the element type of `NSParagraphStyle.textLists`.

Only `NSTextList` is declared, with a trapping `init()`; nothing is declared for `NSTextBlock`.
Nothing about their behavior is specified here.
