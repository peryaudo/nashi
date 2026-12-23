<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/TextAttributes: known gaps

- `NSUnderlineStyle.init(_: Text.LineStyle)` is not declared: it needs SwiftUI's
  `Text.LineStyle`, which is above UIKit.
- `NSTextAttachment` does not declare its conformances to `NSTextAttachmentContainer`,
  `NSTextAttachmentLayout` and `UIAccessibilityContentSizeCategoryImageAdjusting`, nor their
  members. They rest on TextKit types and protocols that no area has transcribed.
- `NSShadow` and `NSTextAttachment` archiving is not specified.
- The pages list every key under Foundation without saying which module of the SDK brings each.
  Nashi declares them all in UIKit, so a file that imports only Foundation sees none of the
  Markdown, translation, inflection and formatting keys.
- `AXSpeechAttributeSSML` and `possessorMorphology` are later than the oracle's iOS and are not
  declared.
- The keys and members whose pages name macOS only are not declared.
- The value types of `textHighlightStyle`, `textHighlightColorScheme`, `textEffect`,
  `writingDirection` and `adaptiveImageGlyph` are not part of this area.
