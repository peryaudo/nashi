// SPDX-License-Identifier: Apache-2.0
// index(before:) moves to the previous member within a range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_before_basic(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let i = s.index(after: s.index(after: s.startIndex))
    r.record("element", s[s.index(before: i)])
}
