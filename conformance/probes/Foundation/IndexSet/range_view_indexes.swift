// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the values of the range view's start and end indexes.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_indexes(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let view = s.rangeView
    r.record("startIndex", view.startIndex)
    r.record("endIndex", view.endIndex)
}
