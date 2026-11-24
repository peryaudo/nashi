// SPDX-License-Identifier: Apache-2.0
// Range view indexes are plain Int values that support arithmetic.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_index_type(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let view = s.rangeView
    let i: IndexSet.RangeView.Index = view.startIndex + 2
    r.record("range", [view[i].lowerBound, view[i].upperBound])
}
