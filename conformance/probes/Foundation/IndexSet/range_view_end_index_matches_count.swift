// SPDX-License-Identifier: Apache-2.0
// The range view's endIndex lies count steps after its startIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_end_index_matches_count(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let view = s.rangeView
    r.record("distance", view.endIndex - view.startIndex)
    r.record("count", view.count)
}
