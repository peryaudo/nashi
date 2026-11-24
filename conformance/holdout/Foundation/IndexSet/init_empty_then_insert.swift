// SPDX-License-Identifier: Apache-2.0
// A new index set accepts members.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_empty_then_insert(_ r: Recorder) {
    var s = IndexSet()
    s.insert(4)
    s.insert(integersIn: 10..<12)
    r.record("members", Array(s))
}
