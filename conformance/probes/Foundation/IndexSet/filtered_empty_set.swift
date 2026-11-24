// SPDX-License-Identifier: Apache-2.0
// filteredIndexSet on an empty set never calls the predicate.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_filtered_empty_set(_ r: Recorder) {
    var calls = 0
    let out = IndexSet().filteredIndexSet { _ in calls += 1; return true }
    r.record("calls", calls)
    r.record("isEmpty", out.isEmpty)
}
