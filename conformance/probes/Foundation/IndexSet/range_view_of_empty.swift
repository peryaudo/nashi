// SPDX-License-Identifier: Apache-2.0
// rangeView(of:) is empty for an empty range, a gap, and an empty set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_of_empty(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("emptyRange", s.rangeView(of: 3..<3).count)
    r.record("gap", s.rangeView(of: 5..<7).count)
    r.record("emptySet", IndexSet().rangeView(of: 0..<10).count)
}
