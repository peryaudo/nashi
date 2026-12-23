<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/TextAttributes: known gaps

- `NSUnderlineStyle.init(_: Text.LineStyle)` is not declared: it needs SwiftUI's
  `Text.LineStyle`, which is above UIKit.
- `NSTextAttachment` does not declare its conformances to `NSTextAttachmentContainer`,
  `NSTextAttachmentLayout` and `UIAccessibilityContentSizeCategoryImageAdjusting`, nor their
  members. They rest on TextKit types and protocols that no area has transcribed.
- `NSShadow` and `NSTextAttachment` archiving is not specified; `encode(with:)` and `init(coder:)`
  are unimplemented.
- The object `fileWrapper` returns has no contents or file name, because Foundation declares no
  member of `FileWrapper`; on iOS it is a regular file `Attachment.png` holding the data's bytes
  or a PNG encoding of the image. Setting a non-nil wrapper is unimplemented for the same reason.
- The pages list every key under Foundation without saying which module of the SDK brings each.
  Nashi declares them all in UIKit, so a file that imports only Foundation sees none of the
  Markdown, translation, inflection and formatting keys.
- `AXSpeechAttributeSSML` and `possessorMorphology` are later than the oracle's iOS and are not
  declared.
- The keys and members whose pages name macOS only are not declared.
- The value types of `textHighlightStyle`, `textHighlightColorScheme`, `textEffect`,
  `writingDirection` and `adaptiveImageGlyph` are not part of this area.

- `NSAttributedString.Key.suggestionHighlight` is documented, but the oracle's compiler has no
  such member, so it has no api-docs entry and is not declared.

## Public probes that stay failing

In `conformance/probes/UIKit/TextAttributes/`:

- `compile_NSUnderlineStyle_init_LineStyle` and `underline_from_line_style` wait for
  `NSUnderlineStyle.init(_:)` over SwiftUI's `Text.LineStyle`.
- `compile_NSTextAttachment_TextKit_conformances` waits for the conformances to
  `NSTextAttachmentContainer`, `NSTextAttachmentLayout` and
  `UIAccessibilityContentSizeCategoryImageAdjusting`.
- `attachment_setting_file_wrapper` waits for Foundation's `FileWrapper`, which has no public
  initializer or members yet (`init(regularFileWithContents:)`, `preferredFilename`,
  `isRegularFile`, `regularFileContents`).
