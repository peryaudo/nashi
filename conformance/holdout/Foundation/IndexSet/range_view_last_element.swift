// SPDX-License-Identifier: Apache-2.0
// The range before the range view's endIndex is the last run.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_last_element(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let view = s.rangeView
    let range = view[view.index(before: view.endIndex)]
    r.record("range", [range.lowerBound, range.upperBound])
}
