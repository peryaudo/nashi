// SPDX-License-Identifier: Apache-2.0
// formIndex(after:) steps over a gap between ranges.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_index_after_crosses_gap(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var i = s.startIndex
    var seen: [Int] = []
    for _ in 0..<5 {
        s.formIndex(after: &i)
        seen.append(s[i])
    }
    r.record("seen", seen)
}
