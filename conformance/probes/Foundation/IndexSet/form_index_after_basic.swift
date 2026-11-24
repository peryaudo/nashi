// SPDX-License-Identifier: Apache-2.0
// formIndex(after:) advances the index in place.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_index_after_basic(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var i = s.startIndex
    s.formIndex(after: &i)
    r.record("element", s[i])
}
