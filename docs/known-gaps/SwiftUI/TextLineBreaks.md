<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/TextLineBreaks: known gaps

The probes the [memo](../../spec/SwiftUI/TextLineBreaks.md) lists have no golden yet, so the rule
there, ICU's places for a break, is not verified against the oracle for Japanese text.

Open, not verified against the oracle:

- A line limit under each truncation mode is recorded with the system font only, and texts of several
  parts with the test font only. The goal's count of 14 public probes is used up.
- The probes draw many texts to find the lines. On the target several take seconds, near the
  runner's limit of 10 s on a loaded machine; a timeout there is the target's cost of laying out and
  drawing a text, not a difference of the lines.
