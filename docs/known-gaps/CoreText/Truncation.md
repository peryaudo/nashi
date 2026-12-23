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
- Review finding open, not verified against the oracle: `Sources/CoreText/CTLineTruncation.swift`:579: CTLineCreateJustifiedLine with an infinite width or NaN factor on a line that has spaces and either no letter gap (such as "a b") or two spaces in a row stops with nashiUnimplemented.
- Review finding open, not verified against the oracle: `Sources/CoreText/CTLineTruncation.swift`:667: CTLineGetOffsetForStringIndex and CTLineCreateTruncatedLine on the result of CTLineCreateJustifiedLine applied to a truncated line: the offsets and the stripped state of the truncated source are not carried over.
- Review finding open, not verified against the oracle: `Sources/CoreText/CTLineTruncation.swift`:558: CTLineCreateJustifiedLine stretching a line that has no gap after its last tab (such as "a\tb") stops with nashiUnimplemented.
- Review finding open, not verified against the oracle: `Sources/CoreText/CTLineTruncation.swift`:620: CTLineCreateJustifiedLine squeezing a line with ideographs and a space before a fullwidth digit (such as "日本 １"), past the spaces' first limit, stops with nashiUnimplemented.
- Review finding open, not verified against the oracle: `Sources/CoreText/CTLineTruncation.swift`:488: CTLineCreateJustifiedLine squeezing most hiragana and katakana: only a sample of the two kana blocks was recorded, and the others are assumed to give as the sampled ones do.
