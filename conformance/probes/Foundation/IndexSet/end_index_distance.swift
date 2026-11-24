// SPDX-License-Identifier: Apache-2.0
// endIndex lies count steps after startIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_end_index_distance(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var i = s.startIndex
    var steps = 0
    while i < s.endIndex {
        s.formIndex(after: &i)
        steps += 1
    }
    r.record("steps", steps)
    r.record("atEnd", i == s.endIndex)
}
