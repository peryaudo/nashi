// SPDX-License-Identifier: Apache-2.0
// An empty range of indexes gives an empty slice.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_subscript_empty_range(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let view = s.rangeView
    let slice = view[view.startIndex..<view.startIndex]
    r.record("isEmpty", slice.isEmpty)
    r.record("count", slice.count)
}
