// SPDX-License-Identifier: Apache-2.0
// isEmpty becomes true when the last member is removed.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_is_empty_after_removing_each(_ r: Recorder) {
    var s: IndexSet = [2, 5]
    s.remove(2)
    r.record("afterOne", s.isEmpty)
    s.remove(5)
    r.record("afterBoth", s.isEmpty)
}
