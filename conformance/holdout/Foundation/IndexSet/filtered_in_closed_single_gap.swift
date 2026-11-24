// SPDX-License-Identifier: Apache-2.0
// filteredIndexSet(in:) with a closed range of one value that is not a member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_filtered_in_closed_single_gap(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var seen: [Int] = []
    let out = s.filteredIndexSet(in: 5...5) { seen.append($0); return true }
    r.record("isEmpty", out.isEmpty)
    r.record("seen", seen)
}
