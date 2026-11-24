// SPDX-License-Identifier: Apache-2.0
// A slice of the range view shares the indexes of the view.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_slice_keeps_indexes(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let view = s.rangeView
    let lower = view.index(after: view.startIndex)
    let slice = view[lower..<view.endIndex]
    r.record("startMatches", slice.startIndex == lower)
    r.record("endMatches", slice.endIndex == view.endIndex)
    let range = slice[slice.startIndex]
    r.record("first", [range.lowerBound, range.upperBound])
}
