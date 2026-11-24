// SPDX-License-Identifier: Apache-2.0
// shift to the left that closes a gap joins the ranges.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_shift_left_joins_ranges(_ r: Recorder) {
    var s: IndexSet = [1, 2, 5, 6]
    s.shift(startingAt: 5, by: -2)
    r.record("ranges", s.rangeView.map { [$0.lowerBound, $0.upperBound] })
}
