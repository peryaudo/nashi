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
- A positive tail indent in a right-to-left paragraph, a paragraph style on a right-to-left script whose direction
  or alignment follows the script, and truncating or justifying a right-to-left line outside a frame.
- A paragraph style in a path that is no rectangle.
- Line bounds options other than `excludeTypographicLeading`, `useGlyphPathBounds` and `useOpticalBounds`, a NaN or
  infinite indent, height or spacing, and a negative `maximumLineSpacing`, when a frame lays the line out.
- Carets and positions of a right-to-left line, other than its offsets.
- Glyph runs, glyph path bounds, and hanging punctuation bounds for lines with an explicit
  right-to-left paragraph base direction.
- `CTLineDraw` and `CTFrameDraw` of a justified, truncated, tabbed or right-to-left line.
- A UIKit paragraph style with hyphenation or text lists.
- Review finding open, not verified against the oracle: `Sources/CoreText/ParagraphLayout.swift`:97: With useGlyphPathBounds in the paragraph style's lineBoundsOptions, CTLineGetOffsetForStringIndex of a justified or truncated line, and CTLineGetStringIndexForPosition and CTLineEnumerateCaretOffsets of any line, are answered without the side-bearing shift.
- Review finding open, not verified against the oracle: `Sources/CoreText/ParagraphLayout.swift`:174: The secondary offsets that CTLineGetOffsetForStringIndex gives behind the trailing spaces of a justified right-to-left line of a frame that ends in a hard break.
- Review finding open, not verified against the oracle: `Sources/CoreText/CTLinePositions.swift`:355: CTLineGetBoundsWithOptions and CTRunGetTypographicBounds of a frame line whose paragraph style sets minimumLineHeight or maximumLineHeight.
- Review finding open, not verified against the oracle: `Sources/CoreText/CTLine.swift`:200: Alignment, suggested width and CTLineGetPenOffsetForFlush of a line with a tab whose last visible character kerns with the trailing space after it.
