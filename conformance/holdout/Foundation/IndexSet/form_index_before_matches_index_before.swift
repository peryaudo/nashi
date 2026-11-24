// SPDX-License-Identifier: Apache-2.0
// formIndex(before:) gives the index that index(before:) returns.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_index_before_matches_index_before(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var i = s.endIndex
    s.formIndex(before: &i)
    r.record("equal", i == s.index(before: s.endIndex))
}
