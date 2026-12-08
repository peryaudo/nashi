// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: a negative shift from inside a range that reaches below the range's start.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_shift_left_inside_range(_ r: Recorder) {
    var s = IndexSet(integersIn: 1..<10)
    s.shift(startingAt: 5, by: -2)
    r.record("members", Array(s))
}
