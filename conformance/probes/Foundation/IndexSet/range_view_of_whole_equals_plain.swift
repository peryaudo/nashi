// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether rangeView(of:) over a range that holds every
// member equals the plain range view.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_of_whole_equals_plain(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("equal", s.rangeView(of: 0..<100) == s.rangeView)
}
