<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/Truncation

Spec memo for making a truncated or a justified `CTLine` from an existing one, for Latin and Japanese text in one
test font. Documentation statements are own-words summaries of the cited pages. Making a line, its typographic
bounds, its string range and the test fonts' registration are in [LineMeasure.md](LineMeasure.md); the offsets,
carets, hit test, bounds with options and pen offset used here to look into a result are in
[LinePositions.md](LinePositions.md).

State of this memo (2026-12-23): the oracle has not been asked. Every point under "Unspecified" is open.

## Sources

Read 2026-12-23 as their DocC data, at most one page per second. `CT` is
`https://developer.apple.com/documentation/coretext`.

| Tag | Page |
|---|---|
| [trunc] | CT/ctlinecreatetruncatedline(_:_:_:_:) |
| [type] | CT/ctlinetruncationtype, its pages `start`, `end`, `middle` and `init(rawvalue:)` |
| [just] | CT/ctlinecreatejustifiedline(_:_:_:) |

The layout chapter of the archived Core Text Programming Guide was also read; no passage of it on truncation or
justification was found.

## Scope

`CTLineCreateTruncatedLine`, `CTLineTruncationType` and `CTLineCreateJustifiedLine`. What is left out is in
[the gaps file](../../known-gaps/CoreText/Truncation.md).

## Documented behavior

Truncated line [trunc] [type]
- D1. `CTLineCreateTruncatedLine(line, width, type, token)` makes a truncated line from a line and returns
  `CTLine?`; nil when the call does not succeed.
- D2. The line is truncated if its width is greater than `width`.
- D3. `start` cuts off the beginning and keeps the end visible, `end` cuts off the end and keeps the start,
  `middle` keeps both the start and the end.
- D4. The token, itself a line, is added where the truncation took place; it is usually U+2026. With a nil token
  none is added and the line is only cut off.
- D5. The token is meant to be narrower than `width`. If it is wider than `width` and truncation is needed, the
  result is nil.
- D6. `CTLineTruncationType` is an enumeration with a `UInt32` raw value. The pages give the three case names and
  no raw values.
- D7. Both functions are available from iOS 3.2.

Justified line [just]
- D8. `CTLineCreateJustifiedLine(line, factor, width)` makes a justified line from a line and returns `CTLine?`;
  nil when the call does not succeed.
- D9. A factor of 1.0 or more justifies fully, one below 1.0 partially, one of 0 or less not at all.
- D10. The line is justified to `width`. A width below the line's own width squeezes the glyphs together.

## The test fonts for these points

Read from the files in `conformance/fonts/` (facts of the files, not of Core Text); 2048 units per em.

- **BIZ UDGothic**: Latin characters, space and `.` advance 1024; kana, U+3000, 。 and U+2026 2048. At size 20:
  10 and 20. No pair positioning. The features of [LinePositions.md](LinePositions.md) join some pairs of
  characters into one glyph, among them the tone letters U+02E5 U+02E9, which are two characters to Swift.
- **Liberation Sans**: U+2026 2048, `.` and space 569. Pairs: `T.` -227, `V.` -188, `P.` -264, `AV` -152,
  `To` -227 (bold -152). No pair of `A`, `T` or `V` with U+2026.

## How the probes are to record

- At most sixty public probes. Widths and offsets as numbers under the text tolerance of PROMPT.md §7.3; nil,
  identity, indexes, counts and flags exactly.
- For the source line, the token and each result: whether it is nil; typographic width, ascent, descent and
  leading; trailing white space width; string range; glyph count; every caret call (x, index, leading flag) in
  order; the bounds with `useGlyphPathBounds`. The carets and the ink bounds are what tell which characters are
  in a result, as runs are not declared. For a result that is not nil also whether it is the same object as the
  source (`===`) and equal to it (`==`).
- A break width is the measured width of the kept characters (as a line of its own) plus that of the token.
  Ask at that sum, 0.01 below and 0.01 above, and record the width passed in.
- BIZ at size 20 makes break widths whole numbers; Liberation Sans 16 shows kerning. Use a token whose size or
  face differs from the line's (BIZ Bold, or another size) where the question is whose metrics a result has.
- Calls that may end the process (nil token at tiny widths, NaN, infinite and negative widths, the empty line,
  a zero width) go in probes of their own.

## Unspecified: confirm with a probe

Truncation: when and what
- T1. A line that fits (width equal to the line's typographic width, above it, or far above it): the same
  object, an equal other one, or an unequal one; with and without a token; and when the token is wider than
  `width` or than the line.
- T2. The width compared with `width` when the line ends in spaces: the typographic width, or that without the
  trailing white space; the same for U+3000, U+00A0 and a final LF or CRLF. Settled by widths between the two
  in "Hello   " and at each of them.
- T3. `end`: how many characters stay. Whether kept plus token may equal `width` (the exact sum, 0.01 below,
  0.01 above); whether the cut is between any two characters or only at word boundaries ("Hello world" at
  widths inside each word); whether spaces before the token stay or go ("Hello world" at the sum for
  "Hello " and for "Hello").
- T4. `start`: the same for the kept suffix, with spaces behind the token.
- T5. `middle`: how the room `width` - token is divided. Equal halves each filled on its own, or characters
  taken in turn from the two ends, or one end first; which end gets the odd one. "abcdefghij" in BIZ at every
  room of 0 to 9 characters and at the sums' neighbours, and a line with narrow characters at one end and wide
  ones at the other ("iiiiiWWWWW" in Liberation Sans, or Latin then kana in BIZ) tells these apart.
- T6. The unit of a cut: a surrogate pair, a composed character (か U+309A, e U+0301), CRLF; and the two tone
  letters U+02E5 U+02E9 that the font joins into one glyph: cut between them or not, and what glyph the kept
  one has.

Truncation: the token and narrow widths
- T7. `width` equal to the token's width, 0.01 above and below it, and between the token alone and the token
  plus one character: nil, the token alone, or something else, for each type.
- T8. `width` 0, negative, NaN, infinite; with and without a token.
- T9. A nil token: how many characters stay at, below and above a break; what a width below the first
  character's gives (nil or a line without glyphs); `middle` with a nil token.
- T10. A token of several characters ("..."), a token with spaces, the empty line as token, a token in another
  font or size: whether the whole token is kept, whether its trailing spaces count, and whether the result's
  ascent, descent and leading take the token's.
- T11. Kerning: whether the last kept glyph's pair with the first removed one stays (`end` after the A of
  "AVAV"), whether the token kerns with the kept glyph beside it ("To" tail and a "." token after T, V or P in
  Liberation Sans), and whether the sum of T3 is the one with or without that kerning.

Truncation: what the result reports
- T12. The string range: that of the source, of the kept characters, or other; the string indexes of the
  carets for the kept characters on both sides of the token and for the token itself, per type.
- T13. Glyph count, trailing white space width, pen offset, the offset at an index inside the removed part and
  the hit test around the token.
- T14. A source line from a frame whose range starts past 0, and a source or token line that is itself
  truncated or justified.
- T15. The empty source line, at a positive, zero and negative width.

Justification: whether and how far
- J1. When the result is nil: width 0, negative, NaN, infinite, far above and far below the line's width; the
  empty line; a line of one character; a line of spaces.
- J2. The result's typographic width at factor 1: exactly `width`, or `width` plus the trailing white space, for
  "Hello world" and "Hello world   "; a width equal to the line's own.
- J3. Factors 0, below 0, 0.25, 0.5, 1, above 1 and NaN: whether the width grows linearly, and whether factor 0
  gives the same object, an equal one or an unequal one.

Justification: where the room goes
- J4. Latin with spaces: all into the spaces, or also between letters; whether this changes with the amount (a
  width 1 above the line's, 20 above, three times it). Caret offsets at every index settle it.
- J5. A single word without spaces; a line of kana and kanji; mixed Latin and Japanese; 、 and 。 and 「」:
  which gaps get how much.
- J6. Leading and trailing spaces, U+3000, U+00A0, a final LF: whether they stretch or count in the width.
- J7. A width below the line's (0.9, 0.5 and 0.1 of it): which gaps shrink, whether there is a least width, and
  whether factor scales the shrinking as it does the stretching.
- J8. Whether pair kerning stays between kerned letters (Liberation Sans "AV To"), and whether joined glyphs
  (the tone letters) stay joined when spread.
- J9. The result's string range, glyph count, ascent, descent, leading, trailing white space width, ink bounds,
  pen offset and hit test; and the same for a source that is a later frame line.

Type
- R1. The raw values of `start`, `end` and `middle`, and `init(rawValue:)` for 0 to 3 and `UInt32.max` (nil or a
  value). No rule is documented to generate them, so the domain is recorded whole.

## Probes

Public probes of `conformance/probes/CoreText/Truncation/`, by point. None has a golden yet.

| Point | Probes |
|---|---|
| T1 | fit_widths |
| T2 | trailing_spaces_compare, trailing_space_kinds |
| T3 | end_breaks_fixed, end_word_boundaries, end_spaces_before_token, end_proportional |
| T4 | start_breaks_fixed, start_spaces_behind_token |
| T5 | middle_rooms_even, middle_uneven_widths, middle_latin_kana |
| T6 | unit_surrogate, unit_composed, unit_tone_letters |
| T7, T8 | token_width_edges, width_zero, width_negative, width_nan, width_infinite, width_degenerate_nil_token |
| T9 | nil_token_breaks |
| T10 | token_several_characters, token_empty_line, token_other_font |
| T11 | kerning_end, kerning_token_pair |
| T12, T13 | result_string_indexes, result_queries |
| T14 | source_frame_line, source_already_truncated, source_justified |
| T15 | empty_source, empty_source_narrow |
| J1 | justify_far_widths, justify_zero_negative, justify_nonfinite_width, justify_empty_line, justify_single_and_blank |
| J2, J3 | justify_exact_width, justify_factors, justify_factor_nan |
| J4, J5, J6 | justify_latin_gaps, justify_single_word, justify_japanese, justify_japanese_punctuation, justify_space_kinds |
| J7, J8, J9 | justify_squeeze, justify_kerned_and_joined, justify_result_queries |
| R1 | type_raw_values |

## Not probed

Beyond the points above:
- Right-to-left, mixed-direction and complex scripts, and removed characters such as U+00AD: the positional
  functions that look into a result do not cover them on the target.
