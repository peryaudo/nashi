// SPDX-License-Identifier: Apache-2.0
// Subscripting the range view by a range of indexes gives a slice of runs.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_subscript_range(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let view = s.rangeView
    let slice = view[view.index(after: view.startIndex)..<view.endIndex]
    r.record("ranges", slice.map { [$0.lowerBound, $0.upperBound] })
    r.record("count", slice.count)
}
