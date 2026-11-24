// SPDX-License-Identifier: Apache-2.0
// A set emptied by removeAll() accepts members again.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_remove_all_then_insert(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.removeAll()
    s.insert(6)
    r.record("members", Array(s))
}
