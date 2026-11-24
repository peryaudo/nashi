// SPDX-License-Identifier: Apache-2.0
// filteredIndexSet(in:) with a closed range applies the predicate inside it.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_filtered_in_closed_predicate(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("members", Array(s.filteredIndexSet(in: 2...13) { $0 > 3 && $0 != 8 }))
}
