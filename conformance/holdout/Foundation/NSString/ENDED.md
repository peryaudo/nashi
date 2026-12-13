<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSString: holdout probe that ended the process

Recorded as R64 requires (protected path).

- Probe: `h17_range_negative_length_h`, discarded (ADR-0108); it never had a golden.
- Call: `Range<String.Index>.init?(_:in:)`, spelled `Range(NSRange(...), in: s)`.
- Receiver: the type `Range<String.Index>`; the target is a Swift `String` literal, `"kettle"`.
- Input: the range `{4, -2}`.
- Precondition: both fields of the `NSRange` are non-negative (the general form is in the memo,
  "Ended the process").
- One step short of the call: `{4, 0}` on `"kettle"`, in `h17_range_zero_length_h`. The same
  behavior is public with other inputs in `h17_range_zero_length`.
