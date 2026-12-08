// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: a negative shift from inside a range that reaches below the range's start.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_shift_left_inside_range_far(_ r: Recorder) {
    var s: IndexSet = [0, 3, 4, 5, 6, 7, 8, 9, 12]
    s.shift(startingAt: 6, by: -4)
    r.record("members", Array(s))
}
