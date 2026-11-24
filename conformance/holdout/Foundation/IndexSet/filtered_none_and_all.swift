// SPDX-License-Identifier: Apache-2.0
// filteredIndexSet with a predicate that rejects or accepts everything.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_filtered_none_and_all(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("none", s.filteredIndexSet { _ in false }.isEmpty)
    r.record("all", s.filteredIndexSet { _ in true } == s)
}
