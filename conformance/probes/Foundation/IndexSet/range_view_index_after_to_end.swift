// SPDX-License-Identifier: Apache-2.0
// Stepping count times with index(after:) reaches the range view's endIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_index_after_to_end(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let view = s.rangeView
    var i = view.startIndex
    for _ in 0..<view.count { i = view.index(after: i) }
    r.record("atEnd", i == view.endIndex)
}
