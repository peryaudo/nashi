// SPDX-License-Identifier: Apache-2.0
// remove(integersIn:) with a closed range of one value removes that member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_remove_closed_single(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.remove(integersIn: 3...3)
    r.record("members", Array(s))
}
