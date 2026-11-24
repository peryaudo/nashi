// SPDX-License-Identifier: Apache-2.0
// filteredIndexSet(in:) with an empty range is empty and calls nothing.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_filtered_in_range_empty_range(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var calls = 0
    let out = s.filteredIndexSet(in: 3..<3) { _ in calls += 1; return true }
    r.record("isEmpty", out.isEmpty)
    r.record("calls", calls)
}
