<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/Truncation

Spec memo for making a truncated or a justified `CTLine` from an existing one, for Latin and Japanese text in one
test font. Documentation statements are own-words summaries of the cited pages. Making a line, its typographic
bounds, its string range and the test fonts' registration are in [LineMeasure.md](LineMeasure.md); the offsets,
carets, hit test, bounds with options and pen offset used here to look into a result are in
[LinePositions.md](LinePositions.md).

State of this memo (2026-12-23): the oracle has answered the public probes; see "Answers of the oracle". Probe names
there are public probes of this area. These probes are a closed set (BACKLOG item `CoreText/Truncation`): what they do
not record traps with the function's name and is listed under "Not probed" and in the gaps file.

## Sources

Read 2026-12-23 as their DocC data, at most one page per second. `CT` is
`https://developer.apple.com/documentation/coretext`.

| Tag | Page |
|---|---|
| [trunc] | CT/ctlinecreatetruncatedline(_:_:_:_:) |
| [type] | CT/ctlinetruncationtype, its pages `start`, `end`, `middle` and `init(rawvalue:)` |
| [just] | CT/ctlinecreatejustifiedline(_:_:_:) |
| [tabs] | https://developer.apple.com/documentation/uikit/nsparagraphstyle/tabstops |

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

## Answers of the oracle

Truncation: whether there is one
- T1, T7, T8. First, a NaN or negative width gives nil, and so does a token wider than the width, even when the
  line would fit (`fit_widths`, `width_negative`, `width_nan`, `token_width_edges`). Then a line no wider than
  the width is returned itself, also at infinity (`fit_widths`, `width_infinite`). Width 0 gives nil
  (`width_zero`, `width_degenerate_nil_token`).
- T2. A line whose width without trailing white space fits, but not with it, comes back as another line without
  that white space and without a token; its string range stays (`trailing_spaces_compare`,
  `trailing_space_kinds`). U+3000 and U+00A0 are trailing white space; a line feed has no width, so such a line
  cuts as usual.
- Below the visible width, the trailing white space does not count against the room: the room is the width less
  the token plus that white space, so "Hello   " at just under 50 gives "Hello…". `start` keeps the longest end
  that fits the room; where no visible character fits it, the white space goes too and `start` leaves the token
  alone (`trailing_space_kinds`). `middle` gives each end half of it, measures the last end without its trailing white space
  and takes that along; the two ends can then share characters. A shared index has one caret, the first end's
  before the last end's before the token's; all the glyphs stay (`trailing_spaces_compare`).

Truncation: what is kept
- T3, T4. Characters are taken as long as their advances in the source line, kerning with removed neighbours
  included, fit in the room; equality fits; word boundaries do not matter (`end_breaks_fixed`,
  `start_breaks_fixed`, `end_word_boundaries`, `end_proportional`). U+0020, U+3000, U+00A0 and line breaks at
  the cut are then left out, with or without a token. For `end` the string range shrinks by their number; for
  `start` the removed indexes cover them (`end_spaces_before_token`, `start_spaces_behind_token`).
- T5. `middle` gives each end half of the width less the token, each filled on its own
  (`middle_rooms_even`, `middle_uneven_widths`, `middle_latin_kana`). Blank characters beside the cut are left
  out, the first end's as for `end` and the last end's as for `start`; the range shrinks by the first end's
  number, and a character past it has no caret (`source_justified`). This holds without a token too, a tab
  counting as blank; a first end that loses all it had leaves the last end one caret pair over the string range
  (`trailing_space_kinds`).
- T6. A surrogate pair, a composed character and a glyph that joins two characters are not split. Where `start`
  removes a joined glyph, the range that the token covers ends after the glyph's first character, and the second
  stays as a character of no width (`unit_surrogate`, `unit_composed`, `unit_tone_letters`).
- T9. A nil token and an empty line as token are alike; a result that would keep nothing is nil. In `end` the
  last kept character takes the string indexes of the removed ones, in `middle` the last of the head. In `start`,
  and in `middle` when nothing is kept in front, the carets of the k kept characters are not where the glyphs
  are: the first k - 1 each have a kth of the first glyph's advance, and the last has the rest. A supplementary
  character in front, or a tab among them, gives them all one caret pair (`trailing_space_kinds`,
  `nil_token_breaks`, `token_empty_line`, `kerning_end`,
  `unit_surrogate`, `unit_composed`, `unit_tone_letters`, `middle_uneven_widths`).
- With a token that keeps nothing beside it, the result is the token over the whole range (`token_width_edges`).
- T10. The whole token is inserted and its full width, trailing spaces included, counts; ascent, descent and
  leading are the largest of all glyphs (`token_several_characters`, `token_other_font`).
- T11. Kept glyphs keep their kerning with a removed neighbour; the token is not kerned with them
  (`kerning_end`, `kerning_token_pair`).

Truncation: what the result reports
- T12. The string range is the source's, except as in T3. The token's characters take the removed indexes in
  order, the last of them the rest (`result_string_indexes`). A token character whose index a kept end has,
  or that is past the line, has no caret (`token_several_characters`).
- T13. The glyph count is that of the kept and the token's glyphs. Caret edges and the hit test are as for any
  line. The offset of an index inside the indexes of the last token character, or without a token of the last
  kept one, is 0 for `end` and its trailing edge for `start` and `middle`; that of an index before all kept ones
  is 0 (`result_queries`, `nil_token_breaks`, `token_empty_line`). In a line that only lost its trailing spaces
  the offsets past the kept characters are 0. Where a `middle` token has no caret and nothing is removed, its
  index has the offset before the token as the primary one and the offset after it as the secondary one
  (`trailing_spaces_compare`).
- T14. A frame line keeps its indexes; a truncated or justified line can be cut again, or be the token
  (`source_frame_line`, `source_already_truncated`, `source_justified`).
  - A line made by `start` without a token is cut again by its glyphs. For `end` and `middle`, its first glyph
    counts as standing at index 0, so k fitting glyphs keep those before index k and remove from k on. Without a
    token what is kept in front is one caret pair from the first index on: for `end` to the line's end, for
    `middle` over one index more than were removed.
  - A line that only lost its trailing spaces keeps, for `start` and `middle`, as the last end the glyphs from
    where the removed range ends (a space without a caret if there are none) and then all its glyphs without
    carets; the removed range ends before as many characters as would have fitted.
  - A token none of whose characters has a caret is left out when the line is cut again. A character without a
    caret counts its width in the first end and none in the last one, and the range removed after it starts at
    its index. Where a line ends in two or three characters without carets, the last end is the last glyph
    alone; with one, it is taken as above. Where that glyph is all that is left, without a token, its one caret
    pair has the indexes 0 and 4294967295 (`source_already_truncated`).
- T15. The empty line is returned itself (`empty_source`), and is nil at widths the token does not fit in
  (`empty_source_narrow`).

Carets of a composed line (`justify_squeeze`, `justify_far_widths`, `justify_space_kinds`,
`justify_kerned_and_joined`)
- The characters stand in the order of their glyphs' origins. The edge between two neighbours is halfway between
  the origin of the first plus its glyph's own width and the origin of the second. The last trailing edge is its
  origin plus its width. Characters that share a glyph share its width and what is added to it equally. The
  caret calls come from left to right (`justify_space_kinds`).

Justification: whether and how far
- J1. A negative or NaN width gives nil. A line with nothing to move (empty, only spaces, one character) comes
  back equal and not identical (`justify_zero_negative`, `justify_nonfinite_width`, `justify_empty_line`,
  `justify_single_and_blank`). Squeezing a line with no gap to shrink gives nil. Width 0 is justified
  (`justify_single_and_blank`).
- J2, J3. The room is the width less the line's width without trailing white space, times the factor limited to
  1; the result's width is that visible width plus the room, and its trailing white space width 0. A factor of 0
  or less, or no room, gives an equal line (`justify_exact_width`, `justify_factors`). Squeezing with a factor
  between 0 and 1 gives nil (`justify_squeeze`).

Justification: where the room goes (s is the font size; U+0020 and U+00A0 are spaces)
- A gap between two glyphs has the mean of their font sizes as its size; a letter gap's share and limit are in
  proportion to it (`source_justified`).
- J4. Room is added after each character that is not a space and is followed by one that is not (a letter gap),
  and to each space. Nothing is added before a space or after the last visible character, nor up to the last
  tab. Spaces grow first, each up to s/2 (a space before another space up to s, and it takes twice the share of
  the others). Then every letter gap grows by d while such a space grows by s/2 + d/2 and a space before a space
  stays at s, until d = 37s/128. The rest goes to the spaces, a space before a space taking twice as much
  (`justify_latin_gaps`, `justify_factors`, `justify_exact_width`, `justify_space_kinds`, `justify_squeeze`).
- J5. Without spaces all letter gaps take shares in proportion to their sizes, without limit. Kana, kanji, Japanese punctuation and
  U+3000 count as letters (`justify_single_word`, `justify_japanese`, `justify_japanese_punctuation`).
- J6. Leading spaces stretch. Trailing spaces, U+3000 and U+00A0 other than the line's last glyph get no
  width, and a space before a line feed has neither width nor advance; a final line feed
  stays where the visible text ends (`justify_space_kinds`, `justify_exact_width`).
- J7. Squeezing: spaces shrink first, each by up to 11s/256 (a space before a space twice that, with twice the
  share); then letter gaps shrink by d with spaces shrinking by 11s/256 + d/2, until d = 11s/128; the rest comes
  from the spaces, without limit, a space before a space taking twice as much. The limits are proportional to
  the size at 16, 20 and 40 points. A factor of 0.25, 0.5 or 0.99 gives nil when squeezing
  (`justify_squeeze`, `justify_far_widths`, `justify_space_kinds`).
  - Squeezing knows these characters (`justify_japanese`, `justify_japanese_punctuation`,
    `justify_kerned_and_joined`, `justify_squeeze`, `justify_single_word`). Letters: every printable ASCII character, every printable character of Latin-1 but the soft hyphen, the letters
    of Latin Extended-A, U+02E5, U+02E9, the quotes and dashes
    U+2010, U+2013 to U+2016, U+2018, U+2019, U+201C, U+201D, U+2025, U+2026, U+2212, the kana with U+309D,
    U+309E, U+30FD and U+30FE, and the fullwidth Latin letters. Ideographs, U+3005 among them. Punctuation
    marks: U+3001, U+3002, U+300C to U+3011, U+301C, U+30A0, U+30FB, U+30FC, U+FF01, U+FF08, U+FF09, U+FF0C,
    U+FF0E, U+FF1A, U+FF1B, U+FF1F and U+FF5E. Fullwidth digits.
  - A gap between two letters has one share; a gap between a letter and an ideograph or punctuation mark, or
    between a fullwidth letter and a fullwidth digit, half a share; a gap between two ideographs or punctuation
    marks, between two fullwidth digits, or between a fullwidth digit and an ideograph, none. Without spaces
    the gaps share the whole room in these proportions without limit, and a line with none that shrinks gets
    nil (`justify_japanese`, `justify_single_word`, `justify_single_and_blank`, `source_justified`).
  - Beside spaces, gaps between letters shrink as Latin ones do. An ideograph or punctuation mark before a
    space makes a gap that shrinks as a space does, but not where a letter stands before it, and a fullwidth
    digit before a space makes none. In a line with ideographs, punctuation marks or fullwidth characters, the
    spaces and these gaps shrink first, equally, each by up to 11s/256 (a space before a space twice that, with
    twice the share). Then a gap of one share shrinks by d and one of half a share by d/2, except that a gap
    from a letter to a run of ideographs, punctuation marks and fullwidth digits that ends before a space does
    not shrink, and d/2 is also taken from each space before a letter, until d = 11s/128. A space before an
    ideograph or punctuation mark gives no such d/2. This holds where no letter gap shrinks too: a space before
    a letter then gives up to 11s/256 more. The rest comes from the spaces and the gaps that shrink as they do,
    equally, a space before a space taking twice as much (`justify_japanese`,
    `justify_japanese_punctuation`).
- J8. Pair kerning stays, and joined glyphs stay joined (`justify_kerned_and_joined`).
- J9. The range, glyph count, ascent, descent and leading are the source's (`justify_result_queries`). A source
  of several fonts is justified as one of one font but for the sizes of its gaps (`source_justified`). A glyph
  without a caret gets no room, and none is added after the last glyph with one (`source_already_truncated`).
- An infinite width or a NaN factor gives a NaN width: the letter gaps take their limit and every other place is
  NaN; a glyph at a NaN position adds only its height to the ink bounds. Without spaces the letter gaps take
  the room itself, so every place after the first is infinite or NaN; an infinitely placed glyph adds nothing to
  the ink (`justify_nonfinite_width`, `justify_factor_nan`).

Tabs
- A tab moves to the next default tab stop, in a line and in a frame. [tabs] documents twelve left stops
  28 points apart; past the last one a tab has no width. A trailing tab is trailing white space
  (`justify_space_kinds`, `source_frame_line`).
- A truncated line takes a tab for a blank character at a cut, and a kept tab keeps the advance it had in the
  source (`trailing_space_kinds`).

Type
- R1. `start` 0, `end` 1, `middle` 2; `init(rawValue:)` keeps any value (`type_raw_values`).

## Probes

Public probes of `conformance/probes/CoreText/Truncation/`, by point.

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

Trapping unless said otherwise. Unspecified: confirm with a probe (none is added to this item's set); the gaps file
gives the observation that would settle each of the first four.
- A `start` cut without a token that keeps, behind its first character, a surrogate pair, composed character, joined
  glyph or kerned pair that the probes do not record there. Recorded behind the first: a supplementary ideograph behind
  another one that stands first (`unit_surrogate`, width 60), a one-glyph accented letter (`unit_composed`, widths 40
  and 50), the joined tone letters (`unit_tone_letters`, width 50) and pairs of `A` and `V` in Liberation Sans
  (`kerning_end`). Not recorded: a surrogate pair behind a first character of one UTF-16 unit; a composed character of
  several glyphs, or the kana with U+309A behind the first; other joined glyphs and kerned pairs. The surrogate
  pair and composed characters (of several glyphs, or on a letter from U+0300 on) trap; joined glyphs and kerned
  pairs follow the recorded rule, since only their identity tells them apart.
- White space at a `middle` cut beyond the records. Recorded without a token: U+0020, U+3000, U+00A0, a line feed, a
  run of two spaces and U+3000, and tabs (`trailing_space_kinds`). Recorded with a token: a single U+0020, U+3000,
  U+00A0 or line feed (`end_spaces_before_token`), tabs and trailing white space (`trailing_space_kinds`,
  `trailing_spaces_compare`). Not recorded: other kinds of white space, and a run of blanks inside the line beside a
  token.
- Squeezing a line without spaces where a gap between two kana, or beside a punctuation mark, is in a setting the
  probes do not record. Recorded unspaced lines are those of `justify_japanese` (kana, kana beside Latin and
  ideographs, Japanese stops and brackets), `justify_japanese_punctuation`, and the ASCII and Latin-1 marks of
  `justify_squeeze` and `justify_single_word`. The marks that `justify_japanese_punctuation` records one by one, and
  its fullwidth letters, stand in lines with spaces (the fullwidth alphabets apart).
- A justified line with spaces of two sizes.
- Squeezing a line without spaces that holds only kana and Japanese punctuation.
- The offsets of a justified truncated line, and cutting one whose source had only lost its trailing white space.
- `CTLineDraw` of a truncated or justified line, or of a line with a tab.
- `CTLineCreateTruncatedLine`: a truncation type other than the three; white space other than U+0020, U+3000,
  U+00A0, tabs and line breaks at a cut; `start` without a token keeping a supplementary character behind its
  first.
- The offsets where the two ends of a `middle` result share characters beside a token.
- Recorded at one or two lines and taken as the rule: cutting a line ending in one to six characters without
  carets; a gap from a letter to a longer run that ends before a space (recorded with a fullwidth letter before
  a kanji and two digits).
- A line ending in more than six characters without carets.
- `CTLineCreateJustifiedLine`: white space other than the recorded kinds; more than two blank characters at
  the end other than spaces and then line breaks; spaces of different gap sizes, that is of two sizes (the inputs of
  `source_justified` with spaces in a 32-point token ask 115 points of a 110-point line, which stays whole, so
  they make no such line).
- Squeezing a line with any character J7 does not name (among them letters beyond Latin Extended-A and letters written with a combining mark, other scripts, half-width kana and other symbols and dashes); a gap between a
  fullwidth letter and a half-width Latin letter or a punctuation mark, or between a fullwidth digit and a
  kana, a half-width letter or a punctuation mark.
- Tabs with the system font: not probed here, since the area measures with the test fonts only and the target
  declares no call that makes a system `CTFont`. A tab in such a line stops with `nashiUnimplemented`.
- Right-to-left, mixed-direction and complex scripts, and removed characters such as U+00AD: the positional
  functions that look into a result do not cover them on the target.
