<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/TextLineBreaks: known gaps

The public judge reports 13/13 passing under `SwiftUI/TextLineBreaks/` (test font). Earlier
system-font gaps are listed in [SystemFont](SystemFont.md), "Line break probes".

- The probes draw many texts to find their lines. Their processor time goes to painting and putting
  together the glyphs (SwiftUI/ManyTextsCost), and is far from the runner's limit of 10 s.
- A line limit under each truncation mode is recorded with the system font only, and texts of
  several parts with the test font only.

## Moved-word alignment

`SystemFont/line_break_moved_word_alignment` has matching text sizes, advances and line ranges.
The test-face origins agree. The body font's ink-derived second-line origin differs by at most
one sample pixel, for example 18 on iOS and 19 on the target for trailing alignment below the
threshold. The largest difference in the signed ink-width deltas is two sample pixels (−1 on
iOS and +1 on the target for the first centered body line in the harbor sample above the
threshold). The ink comparison uses a one-pixel-per-point bitmap. The target aligns against
the measured frame and retains its own glyph rasterization.

## System subheadline columns

- `SystemFont/line_break_column_latin_units`. In the walking paragraph at 300 points, the
  target fits characters 24–49 on the second line at 293 points. iOS records that same
  line at 302.333333 points in the 310-point column and breaks earlier in the 300-point
  column. At 310 points the viewport widths are 302.333333 on iOS and 307.333333 on the
  target. The content heights agree.
- `SystemFont/line_break_column_brackets`. At 320 points the exhibit's second line ends
  at offset 42 on iOS and 41 on the target. The respective viewport widths are
  319.666667 and 306.333333 points. In the 310-point column, where the ranges agree,
  the second-line advances are 305.666667 and 306.333333 points. The content heights agree.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TextContents.swift`:1234: `Text` of several styles (such as Japanese with a bold run) under `multilineTextAlignment(.center)` or `.trailing` whose short final word moves again when drawn at its reported width: the target aligns the drawn lines within their own width, not within the text's frame.

Open, not verified against the oracle: a Japanese paragraph mixed with Latin words and bold runs, in a column about 310
points wide with the system font, takes one line more on iOS than in the target, which makes a `ScrollView` of it
3 points narrower and 20 points longer (an app scenario's recording, 2026-12-26). Which line breaks differ is not
recorded. The column probes above cover Latin units and brackets. The public probe
`SwiftUI/ScrollContainers/wrapping_text_width_by_proposal` records the container, text, scroll view bounds, content
size and resting indicator of a vertical `ScrollView` of Japanese paragraphs with Latin words and bold runs at five
proposed widths, in the strict test font. The target matches all five proposed widths. In each case the
scroll view takes the width of its text stack, and the indicator starts six points from the trailing edge.
The probe records no line ranges. The system font's breaks at `.subheadline` stay unrecorded.
