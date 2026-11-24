// SPDX-License-Identifier: Apache-2.0
// The closed and half-open forms of remove(integersIn:) agree.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_remove_closed_matches_half_open(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var t = s
    s.remove(integersIn: 3...8)
    t.remove(integersIn: 3..<9)
    r.record("equal", s == t)
    r.record("members", Array(s))
}
