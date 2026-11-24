// SPDX-License-Identifier: Apache-2.0
// count(in:) is zero for ranges in a gap, past the end, or on an empty set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_count_in_range_no_overlap(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("gap", s.count(in: 5..<7))
    r.record("past", s.count(in: 20..<30))
    r.record("emptySet", IndexSet().count(in: 0..<10))
}
