<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/TextLineBreaks: known gaps

The seven probes under `SwiftUI/TextLineBreaks/` (test font) pass. The open cases are those of the
system font probes, listed in [SystemFont](SystemFont.md), "Line break probes", and those under
"Not probed" in [the memo](../../spec/SwiftUI/TextLineBreaks.md).

- A line limit under each truncation mode is recorded with the system font only, and texts of
  several parts with the test font only. The goal's count of 14 public probes is used up.
