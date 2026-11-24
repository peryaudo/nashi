// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: contains(integersIn:) with an empty index set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_contains_index_set_empty_argument(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("inFilled", s.contains(integersIn: IndexSet()))
    r.record("inEmpty", IndexSet().contains(integersIn: IndexSet()))
}
