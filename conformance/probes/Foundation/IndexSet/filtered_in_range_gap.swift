// SPDX-License-Identifier: Apache-2.0
// filteredIndexSet(in:) with a range that lies in a gap is empty and calls nothing.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_filtered_in_range_gap(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var calls = 0
    let out = s.filteredIndexSet(in: 5..<7) { _ in calls += 1; return true }
    r.record("isEmpty", out.isEmpty)
    r.record("calls", calls)
}
