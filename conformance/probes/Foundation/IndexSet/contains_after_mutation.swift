// SPDX-License-Identifier: Apache-2.0
// contains(_:) follows insertion and removal.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_contains_after_mutation(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.insert(5)
    s.remove(8)
    r.record("inserted", s.contains(5))
    r.record("removed", s.contains(8))
}
