// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether rangeView(of:) of a part equals the plain range
// view of a set that holds only that part.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_of_part_equals_part_set(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let part: IndexSet = [7, 8, 9, 13]
    r.record("equal", s.rangeView(of: 6..<20) == part.rangeView)
}
