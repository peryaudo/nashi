<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/ParagraphStyles

What lies beside the area ([memo](../../spec/CoreText/ParagraphStyles.md)). Read from the pages under
https://developer.apple.com/documentation/coretext on 2026-12-26.

- **Writing direction of a run of text**: `kCTWritingDirectionAttributeName` has no entry in this area.
- **Right-to-left, mixed direction and vertical text** under a paragraph style: no test font of the project is
  used for them here.
- **UIKit paragraph styles**: how Core Text reads an `NSParagraphStyle` is not on any page read; see U28 of the
  memo.
- **Line bounds options**: the effect of `CTParagraphStyleSpecifier.lineBoundsOptions` is named (typesetter) and
  not described.

Ends in `nashiUnimplemented` with the member's name:
- A positive tail indent in a right-to-left paragraph, a paragraph style on a right-to-left script whose direction or alignment follows the script, and a line of
  `CTLineCreateWithAttributedString` or the typesetter with a right-to-left base direction.
- A paragraph style in a path that is no rectangle.
- Line bounds options other than `excludeTypographicLeading`, `useGlyphPathBounds` and `useOpticalBounds`, a NaN or
  infinite indent, height or spacing, and a negative `maximumLineSpacing`, when a frame lays the line out.
- Carets and positions of a right-to-left line, other than its offsets.
- `CTLineDraw` and `CTFrameDraw` of a justified, truncated, tabbed or right-to-left line.
- A UIKit paragraph style with hyphenation or text lists.
