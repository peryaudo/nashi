// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: when two range views are equal.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_equatable(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let copy = s
    let other: IndexSet = [1, 2]
    r.record("sameSet", s.rangeView == copy.rangeView)
    r.record("otherSet", s.rangeView == other.rangeView)
}
