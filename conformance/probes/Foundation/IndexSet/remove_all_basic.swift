// SPDX-License-Identifier: Apache-2.0
// removeAll() empties the set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_remove_all_basic(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.removeAll()
    r.record("isEmpty", s.isEmpty)
    r.record("count", s.count)
    r.record("first", s.first)
}
