<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/Truncation

The area covers truncated and justified lines made from a single-font, left-to-right line of Latin or Japanese
text.

- Right-to-left, mixed-direction and complex scripts; vertical text; source lines of more than one font or with
  attributes other than the font; runs (`CTRun`, `CTLineGetGlyphRuns`), so a result's glyphs are not read one by
  one.
- Truncation by a paragraph style's line break mode in frames, and `CTTypesetter`.
- The functions still trap for the inputs under "Added after the answers above" and some under "Not probed" in
  [the memo](../../spec/CoreText/Truncation.md): among them other white space at a cut, trailing white space with
  `start` or `middle`, the offsets of a line truncated without a token, and justification with tabs, several fonts
  or consecutive spaces squeezed.
- The probes holding the added inputs wait for the oracle and then for those cases.
