// SPDX-License-Identifier: Apache-2.0
// The one range of a contiguous set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_subscript_single_run(_ r: Recorder) {
    let view = IndexSet(integersIn: 4..<9).rangeView
    let range = view[view.startIndex]
    r.record("range", [range.lowerBound, range.upperBound])
    r.record("count", view.count)
}
