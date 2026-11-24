// SPDX-License-Identifier: Apache-2.0
// A set made from a range is held as that one range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_range_is_one_range(_ r: Recorder) {
    let s = IndexSet(integersIn: 10..<20)
    r.record("ranges", s.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("count", s.count)
}
