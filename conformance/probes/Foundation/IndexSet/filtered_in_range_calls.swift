// SPDX-License-Identifier: Apache-2.0
// filteredIndexSet(in:) calls the predicate only for members inside the range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_filtered_in_range_calls(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var seen: [Int] = []
    _ = s.filteredIndexSet(in: 3..<9) { seen.append($0); return false }
    r.record("seen", seen)
}
