<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/Truncation

The area covers truncated and justified lines made from a single-font, left-to-right line of Latin or Japanese
text.

- Right-to-left, mixed-direction and complex scripts; vertical text; source lines of more than one font or with
  attributes other than the font; runs (`CTRun`, `CTLineGetGlyphRuns`), so a result's glyphs are not read one by
  one.
- Truncation by a paragraph style's line break mode in frames, and `CTTypesetter`.
