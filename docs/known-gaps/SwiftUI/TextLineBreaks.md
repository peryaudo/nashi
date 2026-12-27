<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/TextLineBreaks: known gaps

The first seven probes under `SwiftUI/TextLineBreaks/` (test font) pass. The open cases are those of
the system font probes, listed in [SystemFont](SystemFont.md), "Line break probes", those under
"Not probed" in [the memo](../../spec/SwiftUI/TextLineBreaks.md), and the probes waiting for their
first recordings, named below.

- The probes draw many texts to find their lines. Their processor time goes to painting and putting
  together the glyphs (SwiftUI/ManyTextsCost), and is far from the runner's limit of 10 s.
- A line limit under each truncation mode is recorded with the system font only, and texts of
  several parts with the test font only.
- Open, not verified against the oracle (no golden yet): `Sources/SwiftUI/TextBreaking.swift`: a
  two-line `Text` whose second line is one Japanese word after a Japanese word and a space, whether
  iOS moves the whole preceding word down or splits it (`lone_word_after_space`, test face only).
- Open, not verified against the oracle (no golden yet): `Sources/SwiftUI/TextModifiers.swift`: where
  the drawn lines of a centered or trailing `Text` stand when its short last word moves again at the
  reported width (`SystemFont/line_break_moved_word_alignment`).
- Open, not verified against the oracle (no golden yet): the breaks of Japanese paragraphs in columns
  of 300, 310 and 320 points (`column_*` and `SystemFont/line_break_column_*`).
- The goal's count of 12 new public probes is used up.
