// SPDX-License-Identifier: Apache-2.0
// remove(integersIn:) with a closed range removes its upper bound too.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_remove_closed_basic(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.remove(integersIn: 2...8)
    r.record("members", Array(s))
}
