// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the index values of a range view of a later subrange.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_of_indexes(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let view = s.rangeView(of: 7..<14)
    r.record("startIndex", view.startIndex)
    r.record("endIndex", view.endIndex)
    r.record("count", view.count)
}
