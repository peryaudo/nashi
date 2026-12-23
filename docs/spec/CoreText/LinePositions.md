<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/LinePositions

Spec memo for the positions within a `CTLine`: the offset of a string index, the string index at a position, the
caret offsets, the bounds with options and the pen offset for flush text. For Latin and Japanese text in one test
font. Documentation statements are own-words summaries of the cited pages. Making a line, its typographic bounds,
its string range and the test fonts' registration are in [LineMeasure.md](LineMeasure.md).

State of this memo (2026-12-22): the oracle has answered U1 to U48, and not U49. Probe names below are public probes of this area.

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

## Answers of the oracle to the unspecified points

"Edge" is a caret's x. In the offset probes the secondary offset equals the primary one (U10).

Offsets
- U1. The sum of the advances before the index; the width at the length (`offset_latin`, `offset_japanese`).
- U2. Between the two glyphs of a kerned pair the edge is in the middle of the kerning: the shaped advance less
  half of the (negative) kern. `AV` at 16: 10.078125 of a width 20.15625 (`offset_kerned_pair`).
- U3, U4. An index inside a surrogate pair or a composed character answers the character's end
  (`offset_surrogate_pair`, `offset_composed_character`).
- U5. Several characters in one glyph share its advance equally, two or three of them; an index inside one of
  them answers that one's end (`offset_two_part_ligature`, `offset_three_part_ligature`).
- U6. Trailing spaces have their advances; line separators have none (`offset_trailing_spaces`,
  `offset_trailing_newline`).
- U7, U8. Below the range: 0. At or above its end: the width. The empty line: 0 (`offset_empty_line`,
  `offset_index_next_to_range`, `offset_index_far_outside_range`).
- U9. Indexes count in the whole string (`offset_second_frame_line`).

Index at a position
- U11, U13, U16. Each character turns into the next one at the middle of its two edges, the middle itself
  belonging to the next; before the line the first index, past it the location plus the length. A kerned pair
  uses the edges of U2 (`hit_latin_edges`, `hit_japanese_middles`, `hit_kerned_pair`).
- U12. y does not matter (`hit_vertical_position`).
- U14. Only character boundaries come back; the parts of a ligature of U5 count as characters
  (`hit_surrogate_pair`, `hit_composed_character`, `hit_two_part_ligature`, `hit_three_part_ligature`).
- U15, U17. Trailing spaces count; a trailing LF or CRLF gives the length past the last visible edge
  (`hit_past_trailing_spaces`, `hit_past_newline`). The empty line: -1 (`hit_empty_line`). A later frame line
  answers indexes of the whole string (`hit_second_frame_line`).

Caret offsets
- U18 to U21. For each character in visual order a leading call with its first index, then a trailing call with
  its last index, at the character's two edges; a surrogate pair or composed character is one character, a
  ligature of separate characters several (`carets_latin`, `carets_japanese`, `carets_composed_character`,
  `carets_surrogate_pair`, `carets_two_part_ligature`, `carets_three_part_ligature`, `carets_kerned_pair`).
- U22, U23. Setting the Boolean ends the calls; it is false on entry; all calls come before the return
  (`carets_stop_at_first_call`, `carets_stop_at_third_call`, `carets_called_before_return`).
- U24. The empty line has two calls at 0: index 0 leading and -1 trailing. CR and LF of a CRLF are called
  each on its own (`carets_empty_line`, `carets_only_spaces`, `carets_trailing_newline`,
  `carets_second_frame_line`).

Bounds
- U25. x 0, y -(descent + leading), the full width including trailing spaces, ascent + descent + leading
  (`bounds_no_options_with_font_leading`, `bounds_no_options_without_font_leading`).
- U26. Leading excluded: y -descent, height ascent + descent (`bounds_exclude_typographic_leading`).
- U27. The union of the glyphs' ink boxes at their positions. Glyphs without ink add nothing; a line of spaces
  answers an empty rectangle at its last space (`bounds_glyph_path_latin`, `bounds_glyph_path_japanese`,
  `bounds_glyph_path_blank_ink`).
- U28. Optical bounds and excluded shifts equal no options (`bounds_optical`,
  `bounds_exclude_typographic_shifts`). Language extents, per point of size, in both fonts: 0.186524 more on
  the left, 0.112001 on the right, from -descent - 0.25179 to ascent + 0.157228, the leading not counted
  (`bounds_language_extents`).
- U29. See U37 (`bounds_hanging_punctuation_latin`, `bounds_hanging_punctuation_japanese`). The marks that hang
  contradict [opts] for the dashes U+2013 to U+2015 and the asterisks.
- U30. Optical with glyph path gives the typographic bounds with leading; glyph path ignores excluded leading
  and language extents; excluded leading changes nothing beside language extents (`bounds_combined_options`).
- U31. The empty line: the zero rectangle with and without each option (`bounds_empty_line`).
- U32. Leading 1, shifts 2, hanging 4, glyph path 8, optical 16, language extents 32. An unused bit is kept and
  changes nothing (`option_raw_values`, `option_unused_raw_bit`).

Pen offset
- U33. The factor limited to 0…1 times the free width, not rounded (`pen_offset_factors`,
  `pen_offset_fraction`).
- U34. Trailing white space is not counted: spaces, U+3000, U+00A0, LF (`pen_offset_trailing_spaces`,
  `pen_offset_white_space_kinds`).
- U35. A line wider than a positive width gives a negative offset; width 0 or less gives 0
  (`pen_offset_overflowing_width`).
- U36. The empty line is free over the whole width (`pen_offset_empty_line`).

## Answers to the inputs probed after review

- U37. Hang at both ends: `"` `'` U+2018 U+2019 U+201C « » ‹ ›. At the end only: `.` `,` `-` U+2010 U+201D. At
  the start only: U+201A U+201E. At neither: U+2013 to U+2015, `*`, 、 。 「 」 『 』 〝 〟, U+FF02 U+FF07
  U+FF0A U+FF0C U+FF0D U+FF0E U+FF61 U+FF64 (`bounds_hanging_punctuation_latin`,
  `bounds_hanging_punctuation_japanese`).
- U38. Every mark of a run at an end hangs. Spaces or a line feed behind a mark at the end leave with it; a
  space before a mark at the start keeps the mark in. A mark that is the whole line hangs at each end it can,
  so `"` alone has a negative width. A kerned mark hangs by its advance after shaping
  (`bounds_hanging_punctuation_arrangements`).
- U39. With glyph path the hanging marks' ink is left out. Hanging composes with language extents and excluded
  leading; optical keeps glyph path from applying and composes with the others (`bounds_combined_options`).
- U40. A frame line's offsets and carets are those of its text shaped alone: at its end they can differ from
  its typographic width, which has the kerning with the next line (`offset_kerned_pair`,
  `carets_kerned_pair`).
- U41. Language extents per point of size, in both families: regular faces as U28; bold faces 0.204753 on the
  left, 0.143001 on the right, from -descent - 0.26579 to ascent + 0.157228 (`bounds_language_extents`).

- U42. U+2012 hangs at neither end; U+201B and U+201F hang at the start only
  (`bounds_hanging_punctuation_latin`).
- U43. White space at the end of a line is left out under hanging punctuation with or without a mark, so a line
  of spaces has width 0; white space at the start stays (`bounds_hanging_punctuation_arrangements`).
- U44. The hit test uses the edges of the line shaped alone, as the carets do (`hit_kerned_pair`).
- U45. U+3000 and U+00A0 at the end of a line are left out under hanging punctuation as a space is; 。 before a
  U+3000 stays in (`bounds_hanging_punctuation_arrangements`).
- U46. A default ignorable that is a `Character` of its own (U+00AD, U+200B, U+2060, U+FEFF) belongs to the
  character before it: one caret pair, no index between them, and no glyph. At the line's start it has its own
  caret pair of no width and counts as a glyph, and the hit test answers it together with the character behind
  it (`offset_composed_character`, `carets_composed_character`, `hit_composed_character`).
- U47. A NaN or positive infinite x answers past the end, a negative infinite one the first index; y is not
  read (`hit_latin_edges`). The flush factor is limited to 0…1 and a NaN one stays NaN; a width of 0 or less,
  negative infinity included, gives 0, otherwise a NaN width gives NaN and factor 0 of an infinite width too
  (`pen_offset_factors`).
- U48. A space between two marks at an end stops the run, and a wrapped frame line's marks hang by their
  advances in the line shaped alone (`bounds_hanging_punctuation_arrangements`).

## Asked, not yet answered

- U49. Removed characters in Liberation Sans in further arrangements: two at the start (`\u{AD}\u{200B}ab`), one
  alone (`\u{AD}`) and one between a kerned pair (`A\u{AD}V`), with glyph counts, offsets, carets and hits:
  `offset_composed_character`, `carets_composed_character`, `hit_composed_character`.

## Not probed

- Two or more removed characters at a line's start (each is taken to have its own caret pair and glyph), a line
  of nothing else, and one behind a line separator.
- Right-to-left and mixed-direction text, where the two offsets of D1 differ: the positional functions trap.
  Settled by a Hebrew string in Liberation Sans, both offsets at every index and every caret call.
- Hanging with a mark of the classes [opts] names that U37 does not list (U+FE50 to U+FE52,
  other dashes and quotation marks): traps. BIZ UDGothic and Liberation Sans lack U+2011 and U+FE50 to U+FE52.
- Language extents in weights other than 400 and 700, and in italic or slanted faces: trap.
- A font with optical bounds of its own (an `opbd` table): the test fonts have none.
- A line without string access (D2, D5): no public way to make one is documented here.
- An invalid line (D9): the Swift signature takes a non-optional line.
