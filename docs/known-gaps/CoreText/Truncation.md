<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/Truncation

The area covers truncated and justified lines made from a single-font, left-to-right line of Latin or Japanese
text.

- Right-to-left, mixed-direction and complex scripts; vertical text; source lines of more than one font or with
  attributes other than the font; runs (`CTRun`, `CTLineGetGlyphRuns`), so a result's glyphs are not read one by
  one.
- Truncation by a paragraph style's line break mode in frames, and `CTTypesetter`.

## Open: not recorded by the closed probe set

Each traps with the function's name; the observation is what would settle it. Sizes are in points.

- `CTLineCreateTruncatedLine`, `start`, nil token, a unit kept behind the first character. Observe glyph count, string
  range, caret calls and offsets, and ink bounds of the results for, in BIZ UDGothic 20: "abc\u{2000B}d" at width 50
  (surrogate pair); "abq\u{301}cd" or "abcか\u{309A}d" at widths that keep one character before the composed one
  (composed character); "xyz\u{2E5}\u{2E9}w" at widths 40 and 50 (another place for the joined glyph); and, in
  Liberation Sans 16, "abTo.P.x" (other kerned pairs).
- `CTLineCreateTruncatedLine`, `middle`, white space at a cut: the same values for "abc\u{2003}defghij\u{2003}klm"
  with a nil token and with U+2026, and for "abc  \u{3000}defghij  \u{3000}klm" with U+2026, at widths 60, 80, 90, 100.
- `CTLineCreateJustifiedLine` squeezing a line without spaces between two kana or beside punctuation: caret offsets and
  width for "あいうえお", "カタカナ" and "あ。い「う」え、お" at 0.5, 4, 20 and 40 below their widths.
- `CTLineCreateJustifiedLine` on spaces of two sizes: "ab cd ef gh" at 20 cut to 105 (not 115, which keeps it whole)
  with a 32-point token " … ", then justified to 20 below and 3, 40 and 150 above the result's width.

## Other gaps

- The functions trap for the inputs under "Not probed" in [the memo](../../spec/CoreText/Truncation.md): among
  them spaces of two gap sizes in a justified line, tabs with the system font and squeezing lines with
  characters no record names (letters with a combining mark among them).
- No public probe of the area is left failing.
- Review finding open, not verified against the oracle: `Sources/CoreText/CTLineTruncation.swift`:579: CTLineCreateJustifiedLine with an infinite width or NaN factor on a line that has spaces and either no letter gap (such as "a b") or two spaces in a row stops with nashiUnimplemented. Settled by justifying "a b" and "ab  cd" to an infinite width and with a NaN factor.
- Review finding open, not verified against the oracle: `Sources/CoreText/CTLineTruncation.swift`:667: CTLineGetOffsetForStringIndex and CTLineCreateTruncatedLine on the result of CTLineCreateJustifiedLine applied to a truncated line: the offsets and the stripped state of the truncated source are not carried over. Settled by the offsets of all indexes of a justified truncated line, and by cutting it again.
- Review finding open, not verified against the oracle: `Sources/CoreText/CTLineTruncation.swift`:558: CTLineCreateJustifiedLine stretching a line that has no gap after its last tab (such as "a\tb") stops with nashiUnimplemented. Settled by justifying "a\tb" above its width.
- Review finding open, not verified against the oracle: `Sources/CoreText/CTLineTruncation.swift`:620: CTLineCreateJustifiedLine squeezing a line with ideographs and a space before a fullwidth digit (such as "日本 １"), past the spaces' first limit, stops with nashiUnimplemented. Settled by the caret offsets of "日本 １" squeezed by 0.5, 4 and 20.
- Review finding open, not verified against the oracle: `Sources/CoreText/CTLineTruncation.swift`:488: CTLineCreateJustifiedLine squeezing most hiragana and katakana: only a sample of the two kana blocks was recorded, and the others are assumed to give as the sampled ones do. Settled by squeezing lines that cover both kana blocks.
