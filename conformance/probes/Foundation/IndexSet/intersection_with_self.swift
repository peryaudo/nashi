// SPDX-License-Identifier: Apache-2.0
// intersection of a set with itself is the set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_intersection_with_self(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("equal", s.intersection(s) == s)
}
