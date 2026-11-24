// SPDX-License-Identifier: Apache-2.0
// count agrees with the number of iterated members.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_count_agrees_with_iteration(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var n = 0
    for _ in s { n += 1 }
    r.record("iterated", n)
    r.record("count", s.count)
}
