// SPDX-License-Identifier: Apache-2.0
// Walking the indexes from start to end reads every member in ascending order.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_subscript_walk_all(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var out: [Int] = []
    var i = s.startIndex
    while i != s.endIndex {
        out.append(s[i])
        i = s.index(after: i)
    }
    r.record("members", out)
}
