// SPDX-License-Identifier: Apache-2.0
// first of a set emptied by removeAll() is nil.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_first_after_remove_all(_ r: Recorder) {
    var s: IndexSet = [3, 4]
    s.removeAll()
    r.record("first", s.first)
}
