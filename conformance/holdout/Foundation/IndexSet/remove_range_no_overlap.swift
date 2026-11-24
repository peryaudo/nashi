// SPDX-License-Identifier: Apache-2.0
// remove(integersIn:) of a range without members changes nothing.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_remove_range_no_overlap(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.remove(integersIn: 5..<7)
    s.remove(integersIn: 20..<40)
    r.record("members", Array(s))
}
