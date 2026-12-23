<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/Typesetter

Spec memo for `CTTypesetter` (lines of a chosen string range, suggested line and cluster breaks), the framesetter's
typesetter, the path of a frame, and frames in paths other than one upright rectangle. For Latin and Japanese text
in the test fonts. Documentation statements are own-words summaries of the cited pages. Lines, frames in a
rectangle and the test fonts are in [LineMeasure.md](LineMeasure.md), positions within a line in
[LinePositions.md](LinePositions.md), drawing in [LineDrawing.md](LineDrawing.md). The gaps are in
[the gaps file](../../known-gaps/CoreText/Typesetter.md).

State of this memo (2026-12-23): the oracle has not run for this area.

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

## Unspecified: confirm with a probe

Creation
- U1. `CreateWithAttributedStringAndOptions` with nil: non-nil, and the same lines and breaks as the plain one.
  A typesetter of the empty string: exists, and what (0, 0) and a suggested break at 0 give.
- U2. Equality and hash of a typesetter with itself and with another of the same string: identity or value.

Lines
- U3. A line of (location, length): its string range (in the whole string, or from 0), and whether its width,
  glyph count and trailing white space width are those of the substring shaped alone or keep the kerning with
  what lies outside the range. Liberation Sans, "AVAV": (0, 1) is 10.671875 alone and 9.484375 with the next
  pair; also a range ending in a space before "A", and one starting after a letter that kerns.
- U4. Length 0: (0, 0) and (4, 0) run to the end of the string. (length, 0) and (0, 0) of the empty string: an
  empty line with which range, or a failure.
- U5. A range that ends or starts inside a surrogate pair, a composed character (e + U+0301), a CRLF, a ligature
  of separate characters (U+02E5 U+02E9, BIZ) or か + U+309A: range, glyph count and width of both parts.
- U6. A range over a line feed ("ab\ncd", whole and (0, 3)): one line, as `CTLineCreateWithAttributedString`
  gives, with which width, trailing width and glyph count.
- U7. A line of the whole string against `CTLineCreateWithAttributedString` of the same string: `==`, hash. Two
  lines of one typesetter and range: equal or not.
- U8. Positions on a line with a location above 0: whether `CTLineGetOffsetForStringIndex` and the hit test
  count indexes in the whole string, and offsets from the line's own start.
- U9. The offset of `CreateLineWithOffset` (0, 5, 100, -5, without tabs): range, width, the offset of the first
  index and the bounds with no options unchanged, or shifted by the offset.

Suggested line break
- U10. Against the frame's breaking (LineMeasure U18, U19, U22 to U24, U41, U45), with "aaa bbb ccc" in BIZ at 20:
  at 70, 69.5, 30 and 29.5, the same counts, trailing spaces included, or not. Also multiple spaces, hyphen,
  slash, comma, soft hyphen, zero width space and no-break space.
- U11. Hard breaks: whether the count includes LF, CR, CRLF (2), U+2028, U+2029, also when the text before them
  exactly fills the width, and the count when the start index is at one.
- U12. A start index in the middle of a word, and at or among spaces: whether leading spaces count in the width.
- U13. A width below one character (5), 0 and negative: 0, 1, a whole cluster, or all. A width of
  `Double.greatestFiniteMagnitude` and infinity: the rest of the paragraph or of the string.
- U14. A start index equal to the length: 0, or a failure.
- U15. A word wider than the width: whether the forced break divides a surrogate pair, a composed character, a
  ligature or か + U+309A.
- U16. Kerning in the fit: Liberation Sans 16, "AVAVAVAV" at 29. Three letters are 29.640625 shaped alone (count
  2) and 28.453125 with the pair to the next letter (count 3). Then the width of the line of that count.
- U17. A trailing space that kerns with the last letter: "STOP A" in Liberation Sans 16 at the typographic width
  of the line "STOP" and 0.1 and 0.3 below it; count 5 or less.
- U18. The offset (0, 10, 30, -10) with "aaa bbb ccc" at 70 and without tabs: the same count, or the count for
  the width less the offset (8 against 4 at offset 10 would tell).

Suggested cluster break
- U19. Against the line break: "aaa bbb ccc" at 50 (5 characters for a character break, 4 for a word break).
- U20. Spaces at the edge: "aaa    bbb" at 30: 3 (spaces count against the width), or 7 (they stay on the line).
- U21. What a cluster is: decomposed é, U+2000B, U+845B U+E0100, か + U+309A, U+304B U+3099, æ + U+0300, the
  tone letters U+02E5 U+02E9 (two characters, one glyph) and CRLF, each placed where half of it would fit.
  The answers tell grapheme clusters from glyphs and from UTF-16 units.
- U22. Hard breaks as in U11, and widths below one cluster, 0 and negative as in U13; a start index inside a
  cluster; start index equal to the length.
- U23. Kerning in the fit as in U16; the offset as in U18.

Framesetter and typesetter
- U24. `CTFramesetterCreateWithTypesetter`: the suggested size, fit range and frame lines equal to those of a
  framesetter made from the string.
- U25. `CTFramesetterGetTypesetter`: for a framesetter made from a typesetter, that very object (`===`) or
  another; the same object on two calls; for one made from a string, a typesetter that breaks and makes lines
  as a new one does. Two framesetters of one typesetter: equal or not.

The frame's path
- U26. `CTFrameGetPath`: `==` to the path given, the same object (`===`) or a copy; after the given
  `CGMutablePath` gets another subpath, whether the frame's path and lines change. Its elements for a rectangle,
  an ellipse and two subpaths: as given, or normalized (closed, standardized).

Frames in other paths. Each is BIZ at 20 with a simple text, such as words of three letters.
- U27. A rectangle drawn with move, lines and close, in both directions and from another corner, without the
  close, with `transform` for translation and scale, and from a rect of negative size: the lines and origins of
  `CGPath(rect:)`, or not.
- U28. What origins are measured from: the path's `boundingBox` or `boundingBoxOfPath`. A curve whose control
  points lie far outside the curve tells them apart; a path away from (0, 0) tells both from the path's space.
- U29. A width step (an L-shaped polygon, narrow above and then wide, and the reverse), with the step at
  heights that lie above, below and inside a line's extent: which width each line gets. Candidates: the span at
  the baseline, at the line's top, at its bottom, or the narrowest over ascent plus descent (rounded or not).
- U30. Slanted and curved sides (triangle with its tip up and down, diamond, ellipse): each line's range and
  origin x and y. Whether lines stay on the step of 20 from the top, or move down until something fits; what
  happens to a band too narrow for one character (skipped, or one character anyway).
- U31. Two disjoint rectangles one above the other, with a gap that is no multiple of 20: whether both are
  filled, and whether baselines restart at 18 below the second top or continue the first grid.
- U32. Two disjoint rectangles side by side at the same height, and with tops offset: which is filled first,
  row by row across both or one column then the other, and whether a row gives two `CTLine`s.
- U33. A hole: a rectangle within a rectangle (even-odd by D11, whatever the directions of the two), a squashed
  donut as in [guide] and two partly overlapping rectangles: lines left and right of the hole, their order,
  origins and ranges; the overlap left empty.
- U34. A parallelogram and a rectangle rotated by 30 degrees: ranges and origins.
- U35. A path without area (empty, one line segment, a rectangle of width 0, a rectangle smaller than a line):
  no lines, with which string range and visible range.
- U36. A hard break and an empty line ("aaa\n\nbbb") in a shaped path: whether the break moves to the next span
  in the same row or to the next row.
- U37. `CTFrameGetStringRange`, `CTFrameGetVisibleStringRange` and `CTFrameGetLineOrigins` of such frames: as for
  a rectangle, and the next frame started at the visible end continues the text.

## Not probed

- Ranges and start indexes outside the string (D3 says the line call fails, and the Swift result is not
  optional): each may end the process. Inputs that would settle them, for an 11-character string: the ranges
  (12, 0), (0, 12), (-1, 1); the start indexes -1 and 12.
- Non-nil options and frame attributes (see Scope), and with them other fill rules, path width, clipping paths
  and frame progression.
- A string that needs unreasonable effort (D2).
- Right-to-left, mixed direction, tabs and hyphenation.
