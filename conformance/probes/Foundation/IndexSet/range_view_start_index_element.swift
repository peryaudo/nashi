// SPDX-License-Identifier: Apache-2.0
// The range at the range view's startIndex is the first run.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_start_index_element(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let view = s.rangeView
    let range = view[view.startIndex]
    r.record("range", [range.lowerBound, range.upperBound])
}
