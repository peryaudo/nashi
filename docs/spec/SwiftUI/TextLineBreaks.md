<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/TextLineBreaks

Where a `Text` wider than its proposal breaks its lines. Wrapping in general is in [Text](Text.md),
texts of several parts in [TextContents](TextContents.md), truncation in
[TextModifiers](TextModifiers.md). What is left open is in
[the gaps file](../../known-gaps/SwiftUI/TextLineBreaks.md).

The oracle has not run for this area.

## Source

- [U14] Unicode Standard Annex #14, the line breaking algorithm,
  https://www.unicode.org/reports/tr14/. Apple's documentation of `Text` states no rule for it.

## The target's rule

- A paragraph's places for a break are those ICU gives by [U14] in the `root` locale, whatever the
  environment's locale. Run and part boundaries are no places of their own.
- A line ends at the last place with what is before it fitting the width, its trailing white
  space aside. White space stays on the line it follows.
- Where no place fits, the line ends after the last character that fits, after one at least.
- In a text of two lines, one word alone on the second takes the word before it down
  ([Text](Text.md), "Short final words"; words are what white space parts).
- Truncation cuts as [TextModifiers](TextModifiers.md) states, from the start of the last shown
  line.

`SwiftUI/Text/wrap_break_opportunities`, `wrap_words`, the `wrap_short_end_*` probes and
`SwiftUI/SystemFont/japanese_advance_text_wrapped` record cases of it.

## Not probed

- How iOS treats small kana, the long vowel mark and iteration marks at a line's start (ICU's
  `root` rules start no line with them), closing and opening punctuation, the middle dot and two
  marks in a row: texts in a test font and the system font at widths a little below and above
  each place.
- Whether a mark hangs past the width or is narrowed at a line's end. The target does neither.
- Breaking by phrases under a Japanese locale: one text under `ja_JP` and `en_US`.
- Where a Latin word longer than the line starts and is cut inside Japanese.
- Which text before a lone last word moves with it where there is no white space.
