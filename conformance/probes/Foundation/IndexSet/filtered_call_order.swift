// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the order and number of the predicate's calls.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_filtered_call_order(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var seen: [Int] = []
    _ = s.filteredIndexSet { seen.append($0); return true }
    r.record("seen", seen)
}
