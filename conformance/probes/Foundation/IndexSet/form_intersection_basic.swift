// SPDX-License-Identifier: Apache-2.0
// formIntersection keeps only the common members in place.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_intersection_basic(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.formIntersection([2, 3, 5, 9, 14])
    r.record("members", Array(s))
}
