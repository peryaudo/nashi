// SPDX-License-Identifier: Apache-2.0
// The range at the startIndex of a range view of a later subrange.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_of_later_first_element(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let view = s.rangeView(of: 7..<14)
    let range = view[view.startIndex]
    r.record("first", [range.lowerBound, range.upperBound])
}
