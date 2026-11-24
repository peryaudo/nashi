// SPDX-License-Identifier: Apache-2.0
// insert(integersIn:) of an empty range changes nothing.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_range_empty(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.insert(integersIn: 5..<5)
    r.record("members", Array(s))
}
