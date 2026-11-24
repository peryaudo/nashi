// SPDX-License-Identifier: Apache-2.0
// Repeated integerGreaterThan from the first member visits every member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_integer_search_walks_set(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var out: [Int] = []
    var next = s.first
    while let value = next {
        out.append(value)
        next = s.integerGreaterThan(value)
    }
    r.record("members", out)
}
