// SPDX-License-Identifier: Apache-2.0
// formIntersection gives what intersection returns.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_intersection_matches_intersection(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let other = IndexSet(integersIn: 2...8)
    var c = s
    c.formIntersection(other)
    r.record("equal", c == s.intersection(other))
    r.record("members", Array(c))
}
