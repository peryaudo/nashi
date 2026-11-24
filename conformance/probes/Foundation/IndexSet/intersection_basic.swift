// SPDX-License-Identifier: Apache-2.0
// intersection holds the members common to both sets.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_intersection_basic(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("members", Array(s.intersection([2, 3, 5, 9, 14])))
}
