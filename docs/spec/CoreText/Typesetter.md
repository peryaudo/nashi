<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/Typesetter

Spec memo for `CTTypesetter` (lines of a chosen string range, suggested line and cluster breaks), the framesetter's
typesetter, the path of a frame, and frames in paths other than one upright rectangle. For Latin and Japanese text
in the test fonts. Documentation statements are own-words summaries of the cited pages. Lines, frames in a
rectangle and the test fonts are in [LineMeasure.md](LineMeasure.md), positions within a line in
[LinePositions.md](LinePositions.md), drawing in [LineDrawing.md](LineDrawing.md). The gaps are in
[the gaps file](../../known-gaps/CoreText/Typesetter.md).

State of this memo (2026-12-23): the public probes are recorded, and what they show is under "Answers of the oracle".

## Sources

Read 2026-12-23, the reference pages as their DocC data, at most one page per second. `CT` is
`https://developer.apple.com/documentation/coretext`.

| Tag | Page |
|---|---|
| [Setter] | CT/cttypesetter |
| [create] | CT/cttypesettercreatewithattributedstring(_:) |
| [options] | CT/cttypesettercreatewithattributedstringandoptions(_:_:) |
| [line] | CT/cttypesettercreateline(_:_:), CT/cttypesettercreatelinewithoffset(_:_:_:) |
| [lbreak] | CT/cttypesettersuggestlinebreak(_:_:_:), …suggestlinebreakwithoffset(_:_:_:_:) |
| [cbreak] | CT/cttypesettersuggestclusterbreak(_:_:_:), …suggestclusterbreakwithoffset(_:_:_:_:) |
| [fsts] | CT/ctframesettercreatewithtypesetter(_:), CT/ctframesettergettypesetter(_:) |
| [mkframe] | CT/ctframesettercreateframe(_:_:_:_:) |
| [path] | CT/ctframegetpath(_:) |
| [rule] | CT/kctframepathfillruleattributename, CT/ctframepathfillrule/evenodd |
| [guide] | https://developer.apple.com/library/archive/documentation/StringsTextFonts/Conceptual/CoreText_Programming/LayoutOperations/LayoutOperations.html |

## Scope

The 17 entries of this area in `api-docs/CoreText.json`: the class `CTTypesetter` with `Equatable` and `Hashable`,
its eight functions, `CTFramesetterCreateWithTypesetter`, `CTFramesetterGetTypesetter` and `CTFrameGetPath`. The
behaviour of `CTFramesetterCreateFrame` (declared by LineMeasure) in other paths belongs here too.

A non-nil options dictionary or frame attributes dictionary must trap with the function's name
(`nashiUnimplemented`): `CFDictionary` is not yet a reference type. No probe passes one.

## Documented behavior

- D1. A typesetter takes an attributed string and makes lines of glyphs from it, with character to glyph
  mapping, ordering and positioning such as kerning and tracking. A framesetter uses one to break its lines. [Setter]
- D2. Creation from a string alone gives a typesetter. [create] With options the result is optional; options may
  be nil. By default it is nil for a string that needs unreasonable effort to typeset. [options] No limit is
  given; inputs here stay below 2,000 characters.
- D3. A line is made from a range of the string; length 0 goes on to the end of the string. Location and length
  must lie within the string, or the call fails. The glyphs are in visual order. [line]
- D4. `CreateLine` is `CreateLineWithOffset` with offset 0. The offset is called the line position offset, and no
  page says what it changes. [line]
- D5. A suggested line break is a count of characters from the start index, for use as the length of the line's
  range. The character at the start index takes part. A break comes from a hard break character or from the
  width being full. The form without offset is the one with offset 0. [lbreak]
- D6. A suggested cluster break is like a character break that does not divide a linguistic cluster, with no other
  contextual analysis; a hard break character ends it too. It is meant for a caller's own breaking, such as
  hyphenation. [cbreak] "Cluster" is not defined.
- D7. Manual breaking goes: suggest a count at the start, make the line of (start, count), add the count to the
  start. [guide]
- D8. A framesetter can be made from a typesetter (iOS 12), and gives the typesetter it uses, which the caller
  does not own. [fsts]
- D9. A frame's path can be read back. [path]
- D10. The path gives the frame its shape and need not be rectangular (iOS 4.2). Lines are added until the text
  ends or no more fits. [mkframe] [guide] (The guide shows a squashed donut and columns as separate frames.)
- D11. A path that crosses itself is filled by the even-odd rule unless an attribute says otherwise: text goes
  where an even-odd fill of the path would paint. [rule]

## The test fonts for these points

As in LineMeasure.md and LinePositions.md. BIZ UDGothic at 20: a Latin character is 10 wide, kana and kanji 20,
ascent 17.59765625, descent 2.40234375; in a rectangle the first baseline is 18 below the top and the step is 20.
It joins か + U+309A, æ + U+0300 and U+02E5 + U+02E9 into one glyph; it has U+2000B and U+845B U+E0100.
Liberation Sans at 16: A and V advance 10.671875, the pairs AV and VA are -1.1875.

## How the probes are to record

- At most eighty public probes. Counts, ranges, glyph counts, booleans and path elements' kinds exactly; widths,
  metrics, origins and path points under the text tolerance of PROMPT.md §7.3.
- A line: string range, typographic width, ascent, descent, leading, trailing white space width, glyph count.
- A frame: its string range and visible range; per line, in the order of `CTFrameGetLines`, the range, width,
  trailing white space width and origin.
- A probe registers its font and checks the PostScript name, as in LineMeasure.md.
- Paths are built from `CGPath(rect:transform:)`, `CGPath(ellipseIn:transform:)` and `CGMutablePath` with
  finite coordinates. Text for the shaped paths is long enough not to run out, and in one case shorter.
- Inputs that may end the process (indexes outside the string) go in probes of their own, or are left out.

## Answers of the oracle

The names in brackets are probes under `conformance/probes/CoreText/Typesetter/`. Fonts are BIZ UDGothic at 20
unless a line says otherwise.

Creation
- U1. With nil options the typesetter exists and breaks and makes lines as the plain one does
  [create_options_nil_matches_plain]. Of the empty string, (0, 0) is an empty line and both breaks at 0 give 0
  [line_empty_range_at_end, linebreak_start_at_length].
- U2. A typesetter equals only itself [equality_and_hash].

Lines
- U3. The string range counts in the whole string. A line keeps the kerning of its last glyph with the
  character behind the range: Liberation Sans 16 "AVAV", (0, 1) is 9.484375 wide [line_range_kerning_context].
- U4. Length 0 goes on to the end. An empty line has the range (0, 0), no glyphs, width 0 and metrics 0, also at
  (3, 0) of "abc" [line_length_zero_runs_to_end, line_empty_range_at_end].
- U5. A range may cut a character. Each half of U+2000B takes one glyph of width 20; a combining mark, or U+309A,
  at the start of a line takes a glyph of its own width; the two tone letters apart are 10 wide each, so a line
  does not take in the ligature its last character makes with the next one [the line_split_ probes]. So do
  "\u{301}b" (20 wide, 2 glyphs) and U+309A alone (20, 1) as whole strings [line_split_composed_character].
- U6. A range over a line feed makes one line; (0, 3) of "ab\ncd" is 20 wide with 3 glyphs
  [line_range_over_line_feed].
- U7. A line of the whole string equals that of `CTLineCreateWithAttributedString`, with another hash; two lines
  of one typesetter and range are equal and are not one object [line_equality_with_direct_line].
- U8. A line of a later range counts string indexes in the whole string and offsets from its own start
  [line_positions_of_subrange].
- U9. The offset changes nothing recorded [line_offset_values].

Suggested line break
- U10. The breaks are those of the frame's breaking [the linebreak_ probes].
- U11. The count takes in the hard break, CRLF as 2, also when the text before it fills the width; a start index
  between CR and LF gives 1 [linebreak_hard_breaks, linebreak_start_at_hard_break].
- U12. A start index in a word or at spaces breaks as at a start of the string: leading spaces count
  [linebreak_start_inside_words_and_spaces].
- U13. A width below one character, 0 or negative takes 1; `greatestFiniteMagnitude` and infinity run to the
  end of the paragraph [linebreak_width_below_one_character, …_not_positive, …_huge].
- U14. A start index equal to the length gives 0 [linebreak_start_at_length].
- U15. A forced break divides no surrogate pair, composed character or か + U+309A. It divides the tone letters'
  ligature: "˥˩˥˩" gives 1, 1, 2, 2 at 5, 15, 25, 35, as if the ligature's whole advance stood at its first
  character [linebreak_forced_inside_cluster].
- U16. The fit counts the last glyph's kerning with the next one: 3 at 29 [linebreak_kerning_in_fit].
- U17. It counts the kerning of the last letter with a trailing space: "STOP A" gives 5 at the width of "STOP"
  and 0.1 below, 3 at 0.3 below [linebreak_trailing_space_kerning].
- U18. The offset changes nothing [linebreak_with_offset].

Suggested cluster break
- U19. It falls between any two characters [clusterbreak_against_linebreak].
- U20. Spaces count against the width [clusterbreak_spaces_at_edge].
- U21. It keeps surrogate pairs, composed characters, variation sequences and か + U+309A together, and takes the
  tone letters one at a time, 10 wide each [the clusterbreak_ probes on combined characters and ligatures].
- U22. A hard break ends the count, but of CRLF only the CR is taken, and the LF alone next. A width of 5, 0 or
  negative takes 1. A start index inside a cluster counts from that unit
  [clusterbreak_hard_breaks, …_narrow_widths, …_start_inside_cluster].
- U23. Kerning counts as in U16, and the offset changes nothing [clusterbreak_kerning_in_fit, …_with_offset].

Framesetter and typesetter
- U24, U25. A framesetter made from a typesetter gives that very object and the frames a framesetter of the
  string gives. One made from a string gives the same typesetter on every call. Two framesetters of one
  typesetter are not equal [the framesetter_ probes].
- U26. `CTFrameGetPath` is the very path given; a subpath added to it later shows in the frame's path and not in
  its lines. The elements of a rectangle of negative size are standardized by `CGPath` itself
  [path_identity_of_rect, path_mutated_after_framing, path_elements_of_shapes].

Frames in other paths
- U27. A rectangle drawn by hand, either way round and from either corner, gives the lines of `CGPath(rect:)`.
  Three sides without a close give no line; all four back to the start give the rectangle's lines without one. A
  hand-drawn 100 by 60 rectangle gives the two lines of `CGPath(rect:)`
  [shape_rect_drawn_by_hand, shape_rect_transformed_and_negative].
- U28. Origins are measured from the `boundingBox`, control points included, and the rows of lines too: the
  baselines are the rounded ascent below its top and then one line step apart [shape_curve_with_far_controls].
- U29, U30. Each row takes the stretches of x inside the path at every height from the rounded descent below its
  baseline to the rounded ascent above. A curve counts as chords of equal parameter steps, 16 for a quarter of
  the 200 by 160 ellipse, 64 for the far curve, 8 for a quarter of the circles of side 120 to 130, which
  `CGPath.flattened(threshold:)` of 0.5 gives. A row with
  no stretch is passed over. A stretch too narrow for the next character gets an empty line at that location
  [shape_step_narrow_above, …_wide_above, shape_triangles, shape_diamond_and_oval,
  shape_neck_narrower_than_character]. Liberation Sans 16, which has leading, follows the same rows
  [shape_triangles, shape_step_narrow_above].
- U31, U32. One grid of rows serves all subpaths; a row's stretches fill from left to right, each with its own
  `CTLine` [shape_two_rects_stacked, shape_two_rects_abreast].
- A closed rectangle beside a triangle whose third side is not drawn: each row fills the rectangle and, as a
  stretch of its own, from the rectangle's right side to the triangle's slanted side. So an open subpath is not
  closed. The same holds mirrored, with the triangle on the left. With two closed rectangles beside the triangle,
  a row fills both rectangles and, from the second one's right side, the stretch to the triangle's slanted side, not
  the gap between the rectangles: edges pair from the left, and the one left over also pairs with the edge before it
  [shape_two_rects_abreast].
- U33, U34. The fill is even-odd whatever the directions: holes and overlaps stay empty. Slanted sides follow
  U29 [shape_hole_in_rect, shape_squashed_donut, shape_overlapping_rects, shape_parallelogram_and_rotated].
- U35. The empty path, a segment and a 100 by 10 rectangle give no line. A rectangle of width 0 and height 100
  gives four lines of one character each, the space after "c" with it [shape_without_room].
- U36. What follows a hard break starts on the next row [shape_hard_breaks_around_hole].
- U37. Ranges and origins read as for a rectangle, and a frame from the visible end continues the text
  [shape_continuation_frame].

## Asked again

Cases added after the answers above; the oracle has not answered them.

- U27: the rectangle's rule or the rows' at exactly three line steps (100 by 60): four sides back to the start
  without a close, and `CGPath(rect:)` turned a quarter turn through a transform [shape_rect_drawn_by_hand].
- U13, U22: a forced break directly before a hard break (LF, spaces then LF or CRLF, U+2028, and a first letter
  that fits in a word that does not), for suggested line breaks, frames and cluster breaks
  [linebreak_width_below_one_character, clusterbreak_narrow_widths].

## Not probed

- Ranges and start indexes outside the string (D3 says the line call fails, and the Swift result is not
  optional): each may end the process. Inputs that would settle them, for an 11-character string: the ranges
  (12, 0), (0, 12), (-1, 1); the start indexes -1 and 12.
- Non-nil options and frame attributes (see Scope), and with them other fill rules, path width, clipping paths
  and frame progression.
- A string that needs unreasonable effort (D2).
- Right-to-left, mixed direction, tabs and hyphenation.
- A NaN width of a suggested break traps, as do the breaks of a rotated or sheared font.
- The glyph of half a surrogate pair is taken to be the font's missing glyph. A font whose missing glyph and
  U+2000B differ in width would tell: BIZ's are both 20. Positions on and drawing of such a line trap.
- A path without finite bounds, or with more than 100,000 rows, traps.
