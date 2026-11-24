// SPDX-License-Identifier: Apache-2.0
// shift that starts inside a range splits it.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_shift_right_splits_range(_ r: Recorder) {
    var s = IndexSet(integersIn: 0..<6)
    s.shift(startingAt: 3, by: 4)
    r.record("ranges", s.rangeView.map { [$0.lowerBound, $0.upperBound] })
}
