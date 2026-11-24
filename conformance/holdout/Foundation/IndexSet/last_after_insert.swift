// SPDX-License-Identifier: Apache-2.0
// last follows the insertion of a larger member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_last_after_insert(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.insert(100)
    r.record("last", s.last)
    s.remove(100)
    r.record("lastAfterRemove", s.last)
}
