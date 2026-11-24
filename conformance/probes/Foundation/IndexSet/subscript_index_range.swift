// SPDX-License-Identifier: Apache-2.0
// Subscripting with a range of indexes gives the members between them.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_subscript_index_range(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let lower = s.index(after: s.startIndex)
    let upper = s.index(before: s.endIndex)
    r.record("members", Array(s[lower..<upper]))
}
