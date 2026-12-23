<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/Truncation

The area covers truncated and justified lines made from a single-font, left-to-right line of Latin or Japanese
text.

- Right-to-left, mixed-direction and complex scripts; vertical text; source lines of more than one font or with
  attributes other than the font; runs (`CTRun`, `CTLineGetGlyphRuns`), so a result's glyphs are not read one by
  one.
- Truncation by a paragraph style's line break mode in frames, and `CTTypesetter`.
- The functions trap for the inputs under "Not probed" in [the memo](../../spec/CoreText/Truncation.md): among
  them spaces of two gap sizes in a justified line, tabs with the system font and squeezing lines with
  characters no record names (letters with a combining mark among them).
- No public probe of the area is left failing.
