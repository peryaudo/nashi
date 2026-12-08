// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether rangeView(of:) of the front part equals the plain range view of that part.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_of_front_equals_part_set(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let part = IndexSet(integersIn: 1..<5)
    r.record("equal", s.rangeView(of: 0..<5) == part.rangeView)
}
