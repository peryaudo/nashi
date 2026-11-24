// SPDX-License-Identifier: Apache-2.0
// index(after:) moves from the end of one range to the start of the next.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_after_crosses_gap(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var i = s.startIndex
    for _ in 0..<3 { i = s.index(after: i) }
    r.record("before", s[i])
    r.record("after", s[s.index(after: i)])
}
