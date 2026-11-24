// SPDX-License-Identifier: Apache-2.0
// index(before:) moves from the start of one range to the end of the previous one.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_before_crosses_gap(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var i = s.endIndex
    i = s.index(before: i)
    r.record("last", s[i])
    i = s.index(before: i)
    r.record("previousRange", s[i])
}
