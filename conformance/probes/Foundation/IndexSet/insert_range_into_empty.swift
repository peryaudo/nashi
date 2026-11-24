// SPDX-License-Identifier: Apache-2.0
// insert(integersIn:) into an empty set gives that range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_range_into_empty(_ r: Recorder) {
    var s = IndexSet()
    s.insert(integersIn: 0..<4)
    r.record("equal", s == IndexSet(integersIn: 0..<4))
    r.record("members", Array(s))
}
