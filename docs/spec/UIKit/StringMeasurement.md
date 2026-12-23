<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/StringMeasurement

Spec memo for measuring text held by `NSString` and `NSAttributedString`: `size(withAttributes:)`, `size()`, the two
`boundingRect` methods, the option set `NSStringDrawingOptions` they take and the class `NSStringDrawingContext`.
"Documented behavior" is own-words summaries of the cited pages. "Earlier oracle answers" and "Oracle answers" state only
what a cited golden records. "Unspecified" keeps the questions as they were asked; "Oracle answers" answers them.

## Sources

Read 2026-12-22, at most one page per second, as the JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`. `F` stands for
`https://developer.apple.com/documentation/foundation`, `U` for `https://developer.apple.com/documentation/uikit`.

| Tag | Page |
|---|---|
| [ssize] | F/nsstring/size(withattributes:) |
| [asize] | F/nsattributedstring/size() |
| [sbound] | F/nsstring/boundingrect(with:options:attributes:context:) |
| [abound] | F/nsattributedstring/boundingrect(with:options:context:) |
| [sdraw] | F/nsstring/draw(with:options:attributes:context:) |
| [adraw] | F/nsattributedstring/draw(with:options:context:) |
| [font] | F/nsattributedstring/key/font |
| [opt] | U/nsstringdrawingoptions and the pages of `init(rawValue:)` and its five type properties |
| [ctx] | U/nsstringdrawingcontext and the pages of its five properties |
| [tabs] | U/nsparagraphstyle/tabstops |

The two draw pages are read for what they say of the layout that measuring shares; drawing is not part of the area.

## Scope

- Measuring: `NSString.size(withAttributes:)`, `NSString.boundingRect(with:options:attributes:context:)`,
  `NSAttributedString.size()`, `NSAttributedString.boundingRect(with:options:context:)`.
- One and several lines, each drawing option, width and height limits, empty text, line breaks, more than one font in one
  string. The attribute is `.font` with a `UIFont`.
- At most one hundred public probes, the compile probes included.
- Lines are measured with the test fonts of `conformance/fonts/`, made with `UIFont(name:size:)`. How a probe registers a
  font and checks its face: "The test fonts" of [LineMeasure](../CoreText/LineMeasure.md).
- Ownership: this area holds `NSStringDrawingOptions` and `NSStringDrawingContext` whole, and the three members it adds
  to the two Foundation classes. `NSString.size(withAttributes:)` and `NSAttributedString.Key.font` keep their entries and
  declarations in [UIFontTextStyles](UIFontTextStyles.md); their behavior for more than one line and empty text is
  specified here.
- Out of the area, named in the gaps file: paragraph styles, drawing, other attributes, text without a font.

## Declarations

`Sources/UIKit/NSStringDrawing.swift`. `boundingRect` takes `options` with the default `[]` and a `context` without a
default; `attributes` has the default `nil`. The pages show the option type also as `NSString.DrawingOptions`, which is
the macOS form; on iOS it is `NSStringDrawingOptions`. `minimumTrackingAdjustment` and `actualTrackingAdjustment` are
listed by [ctx] for watchOS only and are not declared.

## Documented behavior

- D1. `size(withAttributes:)` gives the size of the box the string takes when drawn with the attributes. The attributes
  apply to the whole string. The size may be fractional; a caller who sizes a view rounds it up. [ssize]
- D2. `size()` gives the smallest size needed to draw the whole content of the attributed string. It may be
  fractional. [asize]
- D3. `boundingRect` of `NSString` gives the rectangle of the string drawn with the options and attributes within `size`.
  Its origin is the origin of the first glyph. It is the actual bounds of the glyphs; some, spaces for one, may overlap
  the constraint, so the width can exceed that of `size`. The size is fractional. [sbound]
- D4. For `NSAttributedString`, `size` is a guide for laying out: the result may be larger where the whole string needs
  more room; typically the width limit is kept and the height changes. [abound]
- D5. By default the measuring is from the baseline origin and behaves as one line. `usesLineFragmentOrigin` measures
  from the line fragment origin and is what gives several lines. [abound, sbound, opt]
- D6. Of drawing: without `usesLineFragmentOrigin` the origin of the rectangle is the baseline of the one line, the text
  lies above it, and the height of the rectangle is ignored. With it, text is wrapped as needed. [adraw, sdraw] The
  draw pages also say that newline characters are honored and put the following text on a new line; [adraw] does not say
  whether that holds without the option (U5).
- D7. `usesFontLeading` uses the leading of the font for line heights. `usesDeviceMetrics` uses the bounds of the glyph
  images in place of the typographic bounds. [opt]
- D8. `truncatesLastVisibleLine` cuts and adds an ellipsis to the last visible line when the text does not fit. It is
  ignored without `usesLineFragmentOrigin`, and takes effect only with line breaking by words or by characters, which a
  paragraph style sets. [opt]
- D9. `optionsResolvesNaturalAlignmentWithBaseWritingDirection` (iOS 26) decides how natural alignment is resolved; it
  concerns alignment, not the string's extent as documented. [opt]
- D10. A context sets before drawing the smallest scale factor of the font and tells afterwards what was used.
  `minimumScaleFactor` is 0 by default, which means 1; a larger value times the point size is the smallest size allowed.
  `actualScaleFactor` is the factor used in drawing. [ctx]
- D11. `totalBounds` is the rectangle last used by `draw(with:options:context:)`, in the coordinates of the drawn
  string. [ctx] The pages say nothing of its value after `boundingRect` (U12).
- D12. A string without the `.font` attribute is set in Helvetica (Neue) at 12 points. [font]
- D13. No page gives the raw value of an option. The domain is the five named options of [opt]; their raw values must be
  recorded whole.

## Earlier oracle answers

From `conformance/goldens/UIKit/UIFontTextStyles/`, `size(withAttributes:)` of an `NSString` in BIZ UDGothic regular at
12.5, 13 and 20:

- O1. `named_measure_regular_plain`: "Countries" is 56.25 by 12.5, 58.5 by 13, 90 by 20: the width is not rounded.
- O2. Same golden: the empty string has width 0 and the height of one line (the point size for this face).
- O3. `named_measure_regular_spaces`: "ab   " is 31.25, 32.5, 50 wide: the trailing spaces count.
- O4. Same golden: "aa\nbb" is 12.5 by 25, 13 by 26, 20 by 40: the widest line and two line heights.

## Facts of the test fonts

The table and advances of "The test fonts" in [LineMeasure](../CoreText/LineMeasure.md), read from the files. BIZ UDGothic:
ascent 1802, descent 246, gap 0 of 2048; every Latin character measured there advances half an em; no kerning.
Liberation Sans: 1854, 434, 67; proportional, with pair kerning. BIZ places breaks exactly; only Liberation can tell
leading and kerning apart. The oracle answers of that memo are of Core Text; whether these methods agree is asked below,
not assumed.

## Unspecified: confirm with a probe

Unless a size or face is named, BIZ UDGothic regular at 20 (a character is 10 wide, a line 20 high). "Plain" is
`options: []`, "fragment" is `usesLineFragmentOrigin`. A large limit is 1000 by 1000.

- U1. `size()` of an attributed string with one font against `size(withAttributes:)` of the same text: "Countries",
  "ab   ", "aa\nbb", "aaa\n". Also an `NSMutableAttributedString`. Equal, or different in trailing space or lines.
- U2. Empty text: `size()` of `NSAttributedString(string: "")` without attributes and with `.font` given to the
  initializer; `boundingRect` of "" plain and fragment, with and without the font. Zero by zero; width 0 and one line
  height; the height of Helvetica 12.
- U3. Line characters, in `size(withAttributes:)` and fragment: "\n", "aa\n", "aa\n\n", "aaa\n\nbbb", "\r", "\r\n",
  U+2028, U+2029, U+0085, U+000B, U+000C between "aa" and "bb". Which end a line, whether the pair counts once, whether
  a break at the end adds a line.
- U4. Kerning. Liberation at 16: "AV", "To", "Hello, World". "AV" is 20.15625 with pair kerning and 21.34375 without.
- U5. Plain mode, "Countries" and "Ag", large limit: the origin (y the descender, 0, or minus the ascender; x 0) and the
  size. "aa\nbbbb" plain: one line without the break's width (60 wide), or two lines and where the origin then is.
- U6. Plain mode with a limit smaller than the text: "aaa bbb ccc" at (50, 1000), (1000, 5), (50, 5): limits ignored,
  width clipped, or wrapped.
- U7. Fragment mode, width: "aaa bbb ccc" at widths 30, 69.5, 70, 71; "aaa    bbb" at 30 and 50; "abcdefgh" at 30; "abc"
  at 5; "aa-bb/cc" at 40. Where the breaks are (word or character), whether white space at a line's end counts in the
  width (against O3 and D3), and whether the returned width is the widest line or the limit. Origin (0, 0) or not.
- U8. Limits without bound: width 0, height 0, `.greatestFiniteMagnitude`, `.infinity`, negative values, each in plain
  and fragment mode.
- U9. Fragment mode, height: "aaa bbb ccc" at width 30 (three lines, 60) with heights 1, 19, 20, 39.5, 40, 59, 60: the
  result cut to whole lines that fit, cut to the limit, or not cut at all; whether one line is always given.
- U10. Line height and leading. Liberation at 16, "Ag" and "Ag\nAg\nAg" in fragment mode, with and without
  `usesFontLeading`, in `size(withAttributes:)` and `size()`, beside `UIFont.lineHeight`. One line is 17.875 without the
  gap and 18.3984375 with it; candidates also: the gap after the last line or only between lines; rounding per line.
- U11. Line steps at fractional sizes (BIZ 14.4, 12.25, 17.1; three lines): three times the unrounded line height, or
  lines stepped by rounded parts; and whether the width or height is rounded up to a third of a point.
- U12. Context. `nil` against a new context: same rectangle. After `boundingRect`: `actualScaleFactor` and `totalBounds`
  (untouched values or those of the call). A new context's three values. `minimumScaleFactor` read back for 0.5, -1 and
  2. With 0.5 and "aaa bbb" at width 40, plain and fragment: whether measuring shrinks the text and what the factor
  reads.
- U13. `usesDeviceMetrics`, plain and fragment: "a", "Ag", ".", "A V", " ", "" and "aa\nbb", in Liberation at 16:
  origin and size from the glyph images; what spaces and empty text give; which origin it has together with fragment
  mode.
- U14. `truncatesLastVisibleLine`, no paragraph style: "aaa bbb ccc ddd" at width 50 with heights 20, 40, 1000, and with
  the option alone (without fragment mode, D8). Whether it applies, the returned width (with the ellipsis, or the limit)
  and height. The same with a single long word.
- U15. `usesFontLeading` or `truncatesLastVisibleLine` or `optionsResolvesNatural...` alone against plain (D5 to D9).
- U16. Several fonts on one line: BIZ 20 "aa" then Liberation 16 "gg". The height as the largest ascent plus the
  largest descent (20.99) or the largest line height (20); the same with `usesFontLeading`; in plain mode the y of the
  origin; `size()`.
- U17. Several fonts on several lines: a large font on line 2 only; a line feed that carries a different font from its
  line; an empty line between two fonts. Whether each line has its own height and which font an empty line takes.
- U18. Runs of one face and size joined or split: "A" and "V" in two `.font` runs of equal fonts in Liberation (kerned or
  not), and "A" regular with "V" bold. Breaking inside a word made of two fonts.
- U19. `boundingRect` of `NSString` against that of the attributed string of the same text and font, plain and fragment.
- U20. Option values: `rawValue` of each of the five options (record whole), and `init(rawValue:)` with a value holding
  other bits: kept or dropped.

## Oracle answers

Probes are of `conformance/probes/UIKit/StringMeasurement/`; BIZ is BIZ UDGothic, Liberation is Liberation Sans.

- U1, U19. `size()` equals `size(withAttributes:)` for one font, mutable strings included, and the two `boundingRect`
  methods agree (`size_single_line`, `size_multiple_lines`, `size_mutable_after_append`, `string_matches_attributed`),
  but for shrinking: the `NSString` method does not shrink, and returns a factor of 1 (`context_shrink_both_methods`).
- U2. An empty attributed string, whatever attributes it was made with, and an empty `NSString` without attributes are
  0 by 13.8 with a descent of 2.759766; an empty `NSString` with BIZ at 20 is 0 by 20 (`empty_size`, `empty_bounds`).
- U3. "\n", "\r", "\r\n" (once), U+000C, U+0085, U+2028 and U+2029 end a line, and a line end at the end of the text
  adds an empty line. "\n\r" ends two. U+000B ends none and has no width. In "aa\tbb" the second "aa" starts at 28
  (`break_line_feeds`, `break_carriage_returns`, `break_unicode_separators`, `break_control_characters`). The twelve
  stops 28 points apart are the default of [tabs].
- U4. Pair kerning applies, within one run of equal fonts and not across runs of different size
  (`size_proportional_kerning`, `adjacent_runs_kerning`).
- U5, U6. Plain mode measures the first hard line alone. The origin is (0, minus the descent), the height ascent plus
  descent whatever the height limit, and the width is cut to the width limit (`plain_origin_square_face`,
  `plain_origin_proportional`, `plain_with_newline`, `plain_small_limits`).
- U7. Fragment mode breaks at line break opportunities, and inside a word that is wider than the limit; trailing white
  space does not count in the fit. The width is the widest line with its trailing space, cut to the limit; the origin is
  (0, 0) (`wrap_word_widths`, `wrap_runs_of_spaces`, `wrap_long_word`, `wrap_punctuation`, `wrap_proportional`).
  When a height limit drops later lines, the last kept line leaves its trailing space out of the width
  (`dropped_lines_trailing_space_square`, `dropped_lines_trailing_space_proportional`); the lines kept before it keep
  theirs (`dropped_lines_earlier_kept_space`).
- U8. A width of 0, a negative width, `.greatestFiniteMagnitude` and `.infinity` set no limit, and so does a height of
  0. A negative height keeps one line (`limit_zero_width`, `limit_negative`, `limit_greatest_finite`,
  `limit_infinite`, `limit_zero_height`, `height_not_positive_several_lines`).
- U9. Only whole lines within the height are kept, and always one (`height_limit_wrapped`, `height_limit_hard_breaks`).
- U10, U11. A line is ascent plus descent, unrounded. `usesFontLeading` adds the leading to every line, the last one
  included, and in plain mode lowers the origin by it. `UIFont.lineHeight` of Liberation leaves the leading out.
  This contradicts D11 of [UIFontTextStyles](UIFontTextStyles.md) for the leading (`leading_proportional`,
  `leading_proportional_large`, `leading_without_gap`, `fractional_line_steps`,
  `fractional_widths`, `options_alone_against_plain`).
- U12. A new context reads 0, 0 and a zero rectangle, and `minimumScaleFactor` reads back what was set. After measuring,
  `totalBounds` is the returned rectangle and `actualScaleFactor` is 1 unless the text shrank: "Shrinking" below
  (`context_new_values`, `context_minimum_readback`, `context_after_measuring`, `context_nil_or_new`,
  `context_shrink_plain`).
- U13. `usesDeviceMetrics` gives the union of the glyphs' ink, from the baseline in plain mode, whatever the width
  limit, and with y 0 on one line in fragment mode; several lines in fragment mode, wrapped ones included, give the
  typographic rectangle. A blank glyph is an empty rectangle at its position, which the union takes only after another
  glyph: " " and "" give zero, "   " x and width 4.445313 (`glyph_bounds_plain`, `glyph_bounds_fragment`,
  `glyph_bounds_blank`, `glyph_bounds_wrapped_and_narrow`). Those several lines are all of them,
  whatever the height limit, each with its trailing space (`glyph_bounds_wrapped_and_narrow`).
- U14. In fragment mode, when lines are dropped, `truncatesLastVisibleLine` ends the last kept line in the longest
  prefix of the rest of its hard line that fits with U+2026, white space before the ellipsis left out. Without fragment
  mode it does nothing (`truncation_height_limits`, `truncation_long_word`, `truncation_without_fragment_origin`,
  `truncation_proportional_cut`, `truncation_hard_break`, `truncation_cut_after_space`).
- U15. `optionsResolvesNatural...` changes no rectangle (`options_alone_against_plain`,
  `natural_alignment_with_fragment`).
- U16, U17. A line's ascent, descent and leading are each the largest of its characters; the line end's font does not
  count on a line with characters, and an empty line takes the font of its line end (`mixed_fonts_one_line`,
  `mixed_fonts_one_line_large_proportional`, `mixed_fonts_on_line_feed`, `mixed_fonts_empty_line`,
  `mixed_fonts_larger_second_line`).
- U18. Runs of equal fonts shape together; a word of two fonts breaks as one word (`adjacent_runs_kerning`,
  `wrap_inside_two_font_word`).
- U20. The raw values are 1, 2, 8, 32 and 512 in the order of the declarations' fragment origin, leading, device metrics,
  truncation and natural alignment; `init(rawValue:)` keeps other bits (`option_raw_values`, `option_init_other_bits`,
  `option_set_union`).

- Tabs past the twelfth stop: a tab at or past 336 has no width (`tab_stops_far_positions`).
- The default font has no leading (`empty_default_font_leading`).
- An empty line after the last line end takes that line end's font (`trailing_line_other_font`).
- A wrapped line keeps the kerning of its last glyph with the next character of its hard line, in the same font
  (`wrap_between_kerned_pairs`), and the fit at a break counts it (`wrap_fit_at_kerned_pair`).

## Shrinking

With a context whose `minimumScaleFactor` is between 0 and 1, the attributed string's method shrinks text whose lines
are together higher than the height limit: all wrapped lines in fragment mode, the one line otherwise. A negative height
is never met. What follows is inferred: it is a rule that gives every record of `context_shrink_square_words`,
`context_shrink_square_long_word`, `context_shrink_proportional_words`, `context_shrink_proportional_long_word`,
`context_shrink_hard_breaks`, `context_shrink_fragment`, `context_shrink_negative_height`, `context_shrink_two_fonts`,
`context_shrink_with_leading`, `context_shrink_with_truncation`, `context_shrink_with_glyph_bounds` and
`context_shrink_both_methods`.

- A factor `f` sets each point size to `f` times the size, to the nearest quarter point.
- A factor fits when the lines at those sizes are no higher than the limit and none ends inside a word.
- The factor is found by halving the range from the minimum to 1, until it is narrower than 0.01; while nothing above
  the minimum has fitted, halving goes on to seven steps. `actualScaleFactor` is the lower end, not rounded.
- The rectangle is that of the text at those sizes, with the same options: whole lines within the height, truncation,
  leading, device metrics and the plain origin apply to it, as U7, U13 and U14 say.
- An empty string is not shrunk, and the `NSString` method shrinks nothing (`context_shrink_both_methods`).
- The height is that of the text before shrinking: of all its lines in fragment mode, whatever the limit.

## Ended the process

No documented precondition is known. Every trap is `nashiUnimplemented` for behavior that is not established: text
without a font that is not empty, another attribute, a character without a glyph, a NaN limit, device metrics of one
line wider than the width limit in fragment mode, and, in the attributed string's method, a NaN `minimumScaleFactor` on text that does not fit.

## Not probed

Text without `.font` (D12): it needs Helvetica, which is no test font. Right-to-left text and complex scripts: no test
font settles them here.
Also not probed, with what was chosen:

- Device metrics of one line wider than the width limit in fragment mode: "a" in Liberation at width 5.

Asked after the latest review, awaiting the oracle; until it answers, the target keeps the choice named:

- Device metrics with `truncatesLastVisibleLine` under a height limit smaller than the wrapped lines
  (`glyph_bounds_wrapped_and_narrow`): no line is dropped, so none is cut.
