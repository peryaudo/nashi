// SPDX-License-Identifier: Apache-2.0
// The closed and half-open forms of filteredIndexSet(in:) agree.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_filtered_in_closed_matches_half_open(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let a = s.filteredIndexSet(in: 2...8) { $0 % 2 == 0 }
    let b = s.filteredIndexSet(in: 2..<9) { $0 % 2 == 0 }
    r.record("equal", a == b)
    r.record("members", Array(a))
}
