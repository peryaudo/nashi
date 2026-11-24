// SPDX-License-Identifier: Apache-2.0
// rangeView of an empty set has no ranges.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_empty(_ r: Recorder) {
    let view = IndexSet().rangeView
    r.record("count", view.count)
    r.record("isEmpty", view.isEmpty)
    r.record("startIsEnd", view.startIndex == view.endIndex)
}
