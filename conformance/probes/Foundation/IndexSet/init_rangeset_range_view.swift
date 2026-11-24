// SPDX-License-Identifier: Apache-2.0
// The ranges of a RangeSet become the ranges of the index set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_rangeset_range_view(_ r: Recorder) {
    let ranges = RangeSet([1..<3, 3..<5, 8..<9])
    let s = IndexSet(integersIn: ranges)
    r.record("ranges", s.map { $0.rangeView.map { [$0.lowerBound, $0.upperBound] } })
}
