// SPDX-License-Identifier: Apache-2.0
// filteredIndexSet keeps the members the predicate accepts.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_filtered_basic(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("members", Array(s.filteredIndexSet { $0 % 2 == 0 }))
}
