<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/LinePositions

The area covers positions in a single-font, left-to-right line of Latin or Japanese text.

- Right-to-left, mixed-direction and complex scripts; vertical text; lines of more than one font or with
  attributes other than the font; runs (`CTRun`, `CTLineGetGlyphRuns`).
- `CTLineGetImageBounds`, `CTLineDraw`, `CTLineGetTypeID`, the typesetter.
- Truncated and justified lines are [CoreText/Truncation](../../spec/CoreText/Truncation.md).
- `kCFNotFound`, which the hit test's page names as its answer for a line without string access, is not declared.
- `CTLineBoundsOptions` has no member pages for `rawValue` and the set operations; they come from the protocols.
- The positional functions trap on right-to-left characters.
- `useHangingPunctuation` traps on the marks no golden shows; `includeLanguageExtents` traps on slanted faces
  and on weights other than 400 and 700 (the memo's "Not probed").
- Review finding open, not verified against the oracle: `Sources/CoreText/CTLinePositions.swift`:199: CTLineGetBoundsWithOptions with includeLanguageExtents on upright faces of weight 400 or 700 from families other than BIZ UDGothic and Liberation Sans, the system font among them: the margins recorded for those two families are applied.
- Review finding open, not verified against the oracle: `Sources/CoreText/CTLinePositions.swift`:85: CTLineGetGlyphCount, CTLineGetOffsetForStringIndex, CTLineEnumerateCaretOffsets and CTLineGetStringIndexForPosition with a removed character (such as U+00AD or U+200B) directly behind a line separator.
- Review finding open, not verified against the oracle: `Sources/CoreText/CTLinePositions.swift`:148: CTLineGetBoundsWithOptions with useHangingPunctuation and CTLineGetPenOffsetForFlush on lines where a removed character (such as U+200B) follows the trailing white space or a hanging mark.
