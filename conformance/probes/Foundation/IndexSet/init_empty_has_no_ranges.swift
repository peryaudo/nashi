// SPDX-License-Identifier: Apache-2.0
// A new index set has an empty range view and equal start and end indexes.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_empty_has_no_ranges(_ r: Recorder) {
    let s = IndexSet()
    r.record("rangeCount", s.rangeView.count)
    r.record("startIsEnd", s.startIndex == s.endIndex)
    r.record("members", Array(s))
}
