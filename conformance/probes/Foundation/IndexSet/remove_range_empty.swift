// SPDX-License-Identifier: Apache-2.0
// remove(integersIn:) of an empty range changes nothing.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_remove_range_empty(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.remove(integersIn: 3..<3)
    r.record("members", Array(s))
}
