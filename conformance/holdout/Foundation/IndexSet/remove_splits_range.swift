// SPDX-License-Identifier: Apache-2.0
// remove(_:) from the middle of a range splits it in two.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_remove_splits_range(_ r: Recorder) {
    var s = IndexSet(integersIn: 0..<10)
    s.remove(4)
    r.record("ranges", s.rangeView.map { [$0.lowerBound, $0.upperBound] })
}
