// SPDX-License-Identifier: Apache-2.0
// filteredIndexSet(in:) applies the predicate to the members inside a half-open range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_filtered_in_range_basic(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("members", Array(s.filteredIndexSet(in: 2..<9) { $0 % 2 == 1 }))
}
