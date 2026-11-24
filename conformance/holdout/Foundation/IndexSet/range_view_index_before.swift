// SPDX-License-Identifier: Apache-2.0
// The range view's index(before:) steps to the previous run.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_index_before(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let view = s.rangeView
    let i = view.index(before: view.endIndex)
    r.record("step", view.endIndex - i)
    r.record("range", [view[i].lowerBound, view[i].upperBound])
}
