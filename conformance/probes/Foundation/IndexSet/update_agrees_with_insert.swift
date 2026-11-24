// SPDX-License-Identifier: Apache-2.0
// update(with:) leaves the set as insert(_:) does.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_update_agrees_with_insert(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var t = s
    s.update(with: 5)
    s.update(with: 7)
    t.insert(5)
    t.insert(7)
    r.record("equal", s == t)
    r.record("count", s.count)
}
