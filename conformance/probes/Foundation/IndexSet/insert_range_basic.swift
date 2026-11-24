// SPDX-License-Identifier: Apache-2.0
// insert(integersIn:) adds every integer of a half-open range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_range_basic(_ r: Recorder) {
    var s: IndexSet = [1]
    s.insert(integersIn: 5..<8)
    r.record("members", Array(s))
}
