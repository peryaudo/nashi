// SPDX-License-Identifier: Apache-2.0
// contains(_:) at the edges of the ranges and of the set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_contains_edges(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("zero", s.contains(0))
    r.record("first", s.contains(1))
    r.record("rangeEnd", s.contains(4))
    r.record("afterRangeEnd", s.contains(5))
    r.record("last", s.contains(13))
    r.record("afterLast", s.contains(14))
}
