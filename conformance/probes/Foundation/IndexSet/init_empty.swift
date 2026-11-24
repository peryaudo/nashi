// SPDX-License-Identifier: Apache-2.0
// A new index set is empty.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_empty(_ r: Recorder) {
    let s = IndexSet()
    r.record("count", s.count)
    r.record("isEmpty", s.isEmpty)
    r.record("first", s.first)
    r.record("last", s.last)
}
