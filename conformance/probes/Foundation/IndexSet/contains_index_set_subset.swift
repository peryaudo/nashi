// SPDX-License-Identifier: Apache-2.0
// contains(integersIn:) with an index set is true when every member is present.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_contains_index_set_subset(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("subset", s.contains(integersIn: [2, 3, 9] as IndexSet))
    r.record("oneMissing", s.contains(integersIn: [2, 5] as IndexSet))
}
