<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/TextLineBreaks

Where a `Text` wider than its proposal breaks its lines. Wrapping in general is in [Text](Text.md),
texts of several parts in [TextContents](TextContents.md), truncation in
[TextModifiers](TextModifiers.md). What is left open is in
[the gaps file](../../known-gaps/SwiftUI/TextLineBreaks.md).

The oracle has run for this area.

## Source

- [U14] Unicode Standard Annex #14, the line breaking algorithm,
  https://www.unicode.org/reports/tr14/. Apple's documentation of `Text` states no rule for it.

## The target's rule

- A paragraph's places for a break are those ICU gives by [U14] in the `root` locale, whatever the
  environment's locale: `ja_JP` and `en_US` record the same lines, none by phrases
  (`locale_phrase_breaks`, `line_break_locales`). Run and part boundaries are no places of their
  own (`parts_boundary_inside_run`).
- A line ends at the last place with what is before it fitting the width, its trailing white
  space aside. White space stays on the line it follows. No mark hangs or is narrowed
  (`marks_at_line_end`, `two_marks_in_a_row`).
- Where no place fits, the line ends after the last character that fits, after one at least.
  A Latin run too long for a line starts on a line of its own (`long_latin_run_inside`).
- Truncation cuts as [TextModifiers](TextModifiers.md) states, from the start of the last shown
  line.

### Short final words

In a text of two lines whose second is one word, what stands before it moves down.

- After spaces that is the word before it, if the widest line gets narrower
  ([Text](Text.md), "Short final words").
- Where the lone word is Japanese (it holds kana or ideographs), the Japanese up to the last
  place for a break before it moves down, if the widest line gets narrower. A word is one of
  ICU's words (by its dictionary) or marks, the punctuation that ends the line aside:
  `見える|海` becomes `見え|る海`, and a second line that begins with a dash is not one word
  (`lone_last_word`, `line_break_lone_word`, `two_marks_in_a_row`).
- The same rule applies across a space between Japanese words. In all three
  `lone_word_after_space` samples the drawn second line starts with the final
  character before the space.
- One layout moves once. A text is drawn by laying it out again at the width it reported, where
  the second line may be one word again and move once more: `line_break_locales` records the
  width of `温泉へ|出かける` for a text whose drawn lines are `温泉|へ出かける`. A cut or scaled
  text is drawn under the proposal it was sized with.
- After a second wrap, center and trailing alignment still use the measured frame. In
  `line_break_moved_word_alignment`, the test face at a proposal of 161 points reports
  a width of 140 points and draws lines of 120 and 100 points, with centered origins of
  10 and 20 points and trailing origins of 20 and 40 points.
- Three lines and more keep their breaks.

## Probes

The public probes are thirteen with the BIZ UDGothic face, under `SwiftUI/TextLineBreaks/`, and
thirteen with the system font, under `SwiftUI/SystemFont/line_break_*`; seven of each were recorded
first. Each records, for a text at
widths a little below and above the natural width of its first characters (up to the deciding
place), the width offered, the text's size and the characters on each drawn line. The lines are
found by comparing the drawing with texts whose breaks are explicit, in means of blocks of 4 by 4
pixels and the right end of the ink. A line recorded with `~` matches such a text only except near
its right end; `?` matches none.
To draw fewer texts, `line_break_locales` draws first the explicit line nearest in width to the
drawn ink, and gives a case drawn pixel for pixel like an earlier one (under the other locale) that
case's lines.

| Question | Public probes |
|---|---|
| Kana and ideographs between Latin words, units, brackets | `mixed_runs_and_units`, `line_break_mixed_runs` |
| Marks, the long vowel mark, small kana, iteration marks at a line's end; hanging or narrowing | `marks_at_line_end`, `line_break_marks_at_end` |
| Two marks in a row | `two_marks_in_a_row`, `line_break_two_marks` |
| A Latin run longer than the line, a URL, a minus sign, a range | `long_latin_run_inside`, `line_break_long_latin` |
| A lone last word or character, on two and three lines | `lone_last_word`, `line_break_lone_word` |
| `ja_JP` against `en_US` (two sizes in the system font) | `locale_phrase_breaks`, `line_break_locales` |
| `lineLimit(3)` under each truncation mode | `line_break_limit_three` |
| Two parts whose boundary is inside a run | `parts_boundary_inside_run` |
| Paragraphs in columns of 300, 310 and 320 points: kana and kanji; Latin words, digits and units; brackets; commas and full stops; a Markdown bold run across a break | `column_kana_kanji`, `column_latin_units`, `column_brackets`, `column_end_marks`, `column_bold_span`, each also as `line_break_column_*` |
| A lone Japanese word after a space, behind a long Japanese word | `lone_word_after_space` |
| Where the lines of a centered or trailing text stand after a lone word moved | `line_break_moved_word_alignment` |

The `column_*` probes use 15 points (the test face) and `subheadline` (the system font) and record,
beside the lines, each line's range of characters and the natural width of that line alone, the
text's size, and the viewport and content size of a vertical `ScrollView` of at most 40 points of
height in the column. `line_break_moved_word_alignment` records, for each line, where its ink starts
less where the same line's ink starts when drawn alone, which is its origin inside the text's frame.
The five test-face column probes agree with the existing line-break rule at these
widths, including a break inside a bold run. Their measured text sizes and scroll
geometry also match the recordings.
The system subheadline recordings also match for kana and kanji, end marks, and bold
spans. In the Latin-unit and bracket samples, differences in the line advances affect
which breaks fit and the resulting scroll widths. The measured differences are in
[the gaps file](../../known-gaps/SwiftUI/TextLineBreaks.md).

## Not probed

- A lone Japanese word with punctuation after it, or one after a Latin word and a space.
- A lone word in Hangul or another script without spaces.
- A lone Japanese word after a space in the system font.
