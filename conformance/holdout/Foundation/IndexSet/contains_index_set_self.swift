// SPDX-License-Identifier: Apache-2.0
// contains(integersIn:) with the set itself is true, with a superset false.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_contains_index_set_self(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("self", s.contains(integersIn: s))
    r.record("superset", s.contains(integersIn: s.union([20])))
}
