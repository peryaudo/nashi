// SPDX-License-Identifier: Apache-2.0
// formIndex(after:) gives the index that index(after:) returns.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_index_after_matches_index_after(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var i = s.startIndex
    s.formIndex(after: &i)
    r.record("equal", i == s.index(after: s.startIndex))
}
