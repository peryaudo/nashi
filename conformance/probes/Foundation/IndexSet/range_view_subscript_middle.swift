// SPDX-License-Identifier: Apache-2.0
// Subscripting the range view by index gives that run.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_subscript_middle(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let view = s.rangeView
    let range = view[view.index(after: view.startIndex)]
    r.record("range", [range.lowerBound, range.upperBound])
    r.record("length", range.count)
}
