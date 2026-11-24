// SPDX-License-Identifier: Apache-2.0
// formIndex(before:) applied count times from the end reaches startIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_index_before_to_start(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var i = s.endIndex
    var seen: [Int] = []
    for _ in 0..<s.count {
        s.formIndex(before: &i)
        seen.append(s[i])
    }
    r.record("seen", seen)
    r.record("atStart", i == s.startIndex)
}
