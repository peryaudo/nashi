// SPDX-License-Identifier: Apache-2.0
// formIntersection with a disjoint set empties the receiver.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_intersection_to_empty(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.formIntersection([5, 6])
    r.record("isEmpty", s.isEmpty)
    r.record("count", s.count)
}
