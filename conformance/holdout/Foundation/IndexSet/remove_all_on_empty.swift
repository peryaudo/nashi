// SPDX-License-Identifier: Apache-2.0
// removeAll() on an empty set leaves it empty.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_remove_all_on_empty(_ r: Recorder) {
    var s = IndexSet()
    s.removeAll()
    r.record("isEmpty", s.isEmpty)
    r.record("rangeCount", s.rangeView.count)
}
