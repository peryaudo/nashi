// SPDX-License-Identifier: Apache-2.0
// A for-in loop over an index set visits each member once.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_iterator_for_in(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var out: [Int] = []
    for value in s { out.append(value) }
    r.record("members", out)
}
