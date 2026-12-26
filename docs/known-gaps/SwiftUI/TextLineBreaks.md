<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/TextLineBreaks: known gaps

The seven probes under `SwiftUI/TextLineBreaks/` (test font) pass. The open cases are those of the
system font probes, listed in [SystemFont](SystemFont.md), "Line break probes", and those under
"Not probed" in [the memo](../../spec/SwiftUI/TextLineBreaks.md).

- The probes draw many texts to find their lines, and several run near the runner's limit of 10 s
  of processor time. On a loaded machine one can pass the limit and passes again on its own.
- A line limit under each truncation mode is recorded with the system font only, and texts of
  several parts with the test font only. The goal's count of 14 public probes is used up.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TextBreaking.swift`:119: `Text` of two lines whose second line is one Japanese word that follows a Japanese word and a space: whether iOS moves the whole preceding word down or splits it at its last line break place.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TextModifiers.swift`:262: `Text` with `multilineTextAlignment(.center)` or `.trailing` whose short final word moves again when drawn at its reported width: where the drawn lines stand inside the text's frame.
