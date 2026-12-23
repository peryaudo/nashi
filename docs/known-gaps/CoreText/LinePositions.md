<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/LinePositions

The area covers positions in a single-font, left-to-right line of Latin or Japanese text.

- Right-to-left, mixed-direction and complex scripts; vertical text; lines of more than one font or with
  attributes other than the font; runs (`CTRun`, `CTLineGetGlyphRuns`).
- `CTLineGetImageBounds`, `CTLineDraw`, `CTLineGetTypeID`, truncated and justified lines, the typesetter.
- `kCFNotFound`, which the hit test's page names as its answer for a line without string access, is not declared.
- `CTLineBoundsOptions` has no member pages for `rawValue` and the set operations; they come from the protocols.
- The positional functions trap on right-to-left characters.
- `useHangingPunctuation` traps on the marks no golden shows; `includeLanguageExtents` traps on slanted faces
  and on weights other than 400 and 700 (the memo's "Not probed").
- The public probe `bounds_hanging_punctuation_latin` fails: its line with U+2012 needs a fallback from BIZ
  UDGothic, which lacks the character, and lines of more than one font are outside the area. It waits for the
  probe to drop that line or set it in a font that has it.
