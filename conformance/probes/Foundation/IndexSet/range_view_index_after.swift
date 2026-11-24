// SPDX-License-Identifier: Apache-2.0
// The range view's index(after:) steps to the next run.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_index_after(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let view = s.rangeView
    let i = view.index(after: view.startIndex)
    r.record("step", i - view.startIndex)
    r.record("range", [view[i].lowerBound, view[i].upperBound])
}
