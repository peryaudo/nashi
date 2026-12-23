<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/LinePositions

Spec memo for the positions within a `CTLine`: the offset of a string index, the string index at a position, the
caret offsets, the bounds with options and the pen offset for flush text. For Latin and Japanese text in one test
font. Documentation statements are own-words summaries of the cited pages. Making a line, its typographic bounds,
its string range and the test fonts' registration are in [LineMeasure.md](LineMeasure.md).

State of this memo (2026-12-22): the oracle has not run. Nothing here is an oracle answer.

## Sources

Read 2026-12-22 as their DocC data, at most one page per second. `CT` is
`https://developer.apple.com/documentation/coretext`.

| Tag | Page |
|---|---|
| [Line] | CT/ctline |
| [offset] | CT/ctlinegetoffsetforstringindex(_:_:_:) |
| [hit] | CT/ctlinegetstringindexforposition(_:_:) |
| [carets] | CT/ctlineenumeratecaretoffsets(_:_:) |
| [bounds] | CT/ctlinegetboundswithoptions(_:_:) |
| [flush] | CT/ctlinegetpenoffsetforflush(_:_:_:) |
| [opts] | CT/ctlineboundsoptions, its six option pages and init(rawvalue:) |
| [flags] | https://developer.apple.com/documentation/corefoundation/cfoptionflags |

## Scope

The five functions above, `CTLineBoundsOptions` with its six options, and `CFOptionFlags` (the raw value type,
declared by CoreText as the other Core Foundation names are). `CTLine` itself belongs to CoreText/LineMeasure.
What is left out is in [the gaps file](../../known-gaps/CoreText/LinePositions.md).

## Documented behavior

Offset of a string index [offset]
- D1. The answer is the primary offset along the baseline of the caret for the string index; through a non-nil
  pointer comes the secondary one. Where one caret is enough, both are the same. The pointer may be nil.
- D2. A line that does not support string access answers 0.
- D3. The primary offset is where a character of the line's writing direction would be inserted. It is meant to
  be usable as the x of a position given to the hit test.

Index at a position [hit]
- D4. The position is relative to the line's origin. The answer is the index of the character before which the
  next character would be inserted, decided from the string and the line's glyphs.
- D5. It is no less than the first index of the line's string range and no greater than the last one plus 1. A
  line without string access answers `kCFNotFound`.

Caret offsets [carets]
- D6. The block is called once for each logical caret edge of the line, in visual order from left to right. It
  gets the offset relative to the line's origin, a string index, a flag that says whether the edge is the leading
  one in logical order, and a pointer to a Boolean. The page says nothing about that pointer.
- D7. The block is declared escaping. Available from iOS 9.

Bounds [bounds] [opts]
- D8. No options gives the typographic bounds, with typographic leading and shifts.
- D9. The rectangle's coordinates have the line origin as origin, and its origin is its bottom left corner. An
  invalid line gives the null rectangle.
- D10. `excludeTypographicLeading` leaves the leading out; `excludeTypographicShifts` ignores shifts across the
  line from positioning (kerning, baseline alignment); `useHangingPunctuation` lets punctuation (periods,
  commas, hyphens, dashes, quotation marks, asterisks) at either end go into the margin;
  `useGlyphPathBounds` takes the bounds of the glyph paths; `useOpticalBounds` takes optical bounds and
  overrides `useGlyphPathBounds`; `includeLanguageExtents` adds room for glyph sequences common in various
  languages and has no effect together with `useGlyphPathBounds`.
- D11. `CTLineBoundsOptions` is an option set over `CFOptionFlags`, which is `UInt` [flags].

Pen offset [flush]
- D12. The answer is the offset from the pen position that draws the line flush within the given width. A factor
  of 0 or less is flush left, 1 or more flush right, between them a degree of centring, 0.5 the centre.

## The test fonts for these points

Read from the files in `conformance/fonts/` (facts of the files, not of Core Text); 2048 units per em.

- **BIZ UDGothic** (both faces). Latin characters advance 1024 and kana, kanji and Japanese punctuation 2048:
  at size 20, 10 and 20 wide. It has no pair positioning and no `GDEF` table, so no ligature caret positions.
- Its `ccmp` and `liga` features join two characters into one glyph: か き く け こ and katakana カ キ ク ケ コ セ ツ ト ㇷ
  followed by U+309A; æ, ə, ʌ, ɔ, ɑ, ɚ followed by U+0300 or U+0301; the tone letters U+02E5 U+02E9 in either
  order. `fi` is not joined; U+FB01 is a character of its own.
- It has U+2000B (a surrogate pair), and variation selector sequences (for example U+845B U+E0100). It has no
  emoji and no U+20BB7.
- U+304B U+3099 is not joined by the font's features; its canonical composition U+304C is in the font.
- **Liberation Sans** has kerning (`AV` -152, `To` -227 units; more in LineMeasure.md) and no Japanese. Under its
  Latin script `ccmp` joins the tone letters U+02E5 U+02E9 U+02E9 into one glyph; `fi` is not joined.

## How the probes are to record

- At most eighty public probes. Offsets, rectangles and pen offsets as numbers under the text tolerance of
  PROMPT.md §7.3; indexes, flags and call counts exactly. For caret offsets, every call in order.
- With each line its typographic width, ascent, descent, leading, string range and glyph count, and the
  PostScript name of the font, as in LineMeasure.md.
- A rectangle that is null or infinite is recorded as such a flag, not as numbers.
- BIZ at size 20 makes candidates easy to tell apart; Liberation Sans 16 for kerning and nonzero leading.
- Inputs that may end the process (string indexes outside the range) go in probes of their own.

## Unspecified: confirm with a probe

Offset of a string index
- U1. Each index 0 to length of "Hello" and "日本語テキスト" (BIZ), and of a mixed "a日b": whether the offset is the sum of the
  advances before it, and the value at the length.
- U2. A kerned pair (Liberation "AV", "To"): the offset of index 1 with the pair adjustment (first advance less
  the kern) or the unadjusted advance, or a value between.
- U3. An index inside a surrogate pair (U+2000B between two letters): the offset of the pair's start, of its end,
  or between.
- U4. An index inside a composed character: decomposed "e" + U+0301, "か" + U+3099, U+845B + U+E0100 (indexes 1
  and 2). Start, end, or a fraction of the advance.
- U5. An index inside a ligature: "か" + U+309A, "æ" + U+0301, U+02E5 U+02E9 in BIZ; the three tone letters in
  Liberation Sans (indexes 1 and 2). Candidates: start of the glyph, its end, equal parts of its advance. These
  differ for two parts and for three.
- U6. Trailing white space and a trailing line feed ("ab  ", "ab\n", "ab\r\n"): the offsets of the indexes there.
- U7. The empty line: the offset of index 0, and of 1.
- U8. Indexes below the range and above its end (-1, -100, length + 1, 100): an end's offset, 0, or the process ends.
- U9. A line that starts at a nonzero string location (the second line of a frame): whether the index is counted
  in the whole string, and the answer for an index of the earlier line.
- U10. The secondary offset in left-to-right text at every index above: equal to the primary, or not; whether it
  is written when the answer is for an index out of range.

Index at a position
- U11. In "Hello" at y = 0: x = -10, 0, just left of, at, and just right of the middle of a character, its edges,
  the width, the width + 100. The rounding rule and the side of an exact middle (two different characters).
- U12. Whether y matters: the same x with y = -100 and 100.
- U13. Full-width text ("日本語"): the switch at the middle of each 20-wide glyph.
- U14. Inside a surrogate pair, composed character and ligature (the strings of U3 to U5), at x in each quarter
  and three quarters of each glyph: whether an inner index can come back, and where the answer changes.
- U15. Past the end of a line with trailing spaces and with a trailing line feed: the length, or the index before
  the line feed or the spaces. Whether D5's upper bound is the range's location plus length.
- U16. A kerned pair: whether the switch is at the middle of the unadjusted or of the adjusted advance.
- U17. The empty line: the location, 0 or -1. A line with a nonzero location: index in the whole string.

Caret offsets
- U18. "ab" and "日本": the number of calls, and offset, index and leading flag of each. Candidates include two calls
  for each character (with equal offsets at a shared boundary) and one for each boundary.
- U19. A surrogate pair and the composed strings of U4: calls for each code unit, each scalar or each grapheme,
  and which index the trailing edge carries (the first or the last unit).
- U20. The ligatures of U5: calls for each character of the ligature or for the glyph, and their offsets.
- U21. A kerned pair: the offsets of the two edges at the shared boundary, against U2.
- U22. Setting the Boolean to true in the first and in the third call: whether later calls still come, and its
  value on entry of each call.
- U23. Whether the calls come before the function returns (count them right after it).
- U24. The empty line, a line of spaces, "ab\n" and a line with a nonzero location: the calls.

Bounds
- U25. No options: x, y, width and height against the typographic bounds; in Liberation Sans, where the leading
  goes (y = -descent - leading, or y = -descent with the leading on top). Trailing white space in the width.
- U26. `excludeTypographicLeading`: what changes in y and height, with leading (Liberation) and without (BIZ).
- U27. `useGlyphPathBounds`: the ink rectangle for "Hello", "gjy", "日本語", "。", spaces only and "a  " (null,
  empty, or zero-width; where the empty one lies); exact outline or rounded.
- U28. `useOpticalBounds`, `excludeTypographicShifts`, `includeLanguageExtents` each on one Latin and one Japanese
  line in each font, against no options.
- U29. `useHangingPunctuation`: lines that start or end with `.`, `,`, `-`, quotation marks, `*`, 、 。 「 」: which
  side and by how much; which of these characters count.
- U30. The combinations D10 names (optical with glyph path, language extents with glyph path) and leading
  excluded together with glyph path or language extents.
- U31. The empty line: null, zero, or a rectangle with a height, with and without each option.
- U32. The raw values of the six options. No rule generates them, so the domain is recorded whole: all six, their
  union, `[]`, and `init(rawValue:)` with 0 and with a bit that no option uses (whether it is kept, and the
  bounds it gives).

Pen offset
- U33. Factors -1, 0, 0.3, 0.5, 1 and 2 with "Hello" in width 200: whether the answer is the factor, limited to 0…1,
  times the free width; whether it is rounded (a width that leaves a fraction, such as 101 at 0.5, or size 13).
- U34. Trailing white space: "ab  " at size 20 in width 100 at factor 1 gives 80 if the spaces are not counted, 60
  if they are. Also an ideographic space U+3000, a no-break space, a trailing line feed, and a line of spaces only.
- U35. A line wider than the width: a negative offset or 0, at factors 0, 0.5 and 1. Width 0 and negative width.
- U36. The empty line at each factor.

## Not probed

- Right-to-left and mixed-direction text, where the two offsets of D1 differ. Settled by a Hebrew string in
  Liberation Sans, both offsets at every index and every caret call.
- A line without string access (D2, D5): no public way to make one is documented here.
- An invalid line (D9): the Swift signature takes a non-optional line.

The public probes cover U1 to U36; the oracle has not answered any of them yet.
