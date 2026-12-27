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
- One layout moves once. A text is drawn by laying it out again at the width it reported, where
  the second line may be one word again and move once more: `line_break_locales` records the
  width of `温泉へ|出かける` for a text whose drawn lines are `温泉|へ出かける`. A cut or scaled
  text is drawn under the proposal it was sized with.
- Three lines and more keep their breaks.

## Probes

The public probes are seven with the BIZ UDGothic face, under `SwiftUI/TextLineBreaks/`, and
seven with the system font, under `SwiftUI/SystemFont/line_break_*`. Each records, for a text at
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

## Not probed

- A lone Japanese word with punctuation after it, or one after a Latin word and a space.
- A lone word in Hangul or another script without spaces.
- A two-line Japanese text whose second line is a lone word after a space, with the
  preceding Japanese word long enough to distinguish moving the whole word from moving
  one character. The `spacedWord` cases in `lone_last_word` end in `と 遊ぶ` on the
  drawn second line. That line includes two space-delimited words, so its final
  appearance alone does not identify the rule for the initial break.
- The origins of the drawn lines in a centered or trailing Japanese text when sizing
  moves a short last word and drawing moves it again at the reported width.
- The line ranges and advances of mixed Japanese and Latin paragraphs in 300, 310
  and 320 point proposals, with and without bold. The existing short samples do
  not isolate differences between the two fonts' advances at those widths.
