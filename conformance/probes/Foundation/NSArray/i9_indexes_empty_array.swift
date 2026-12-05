// SPDX-License-Identifier: Apache-2.0
// I9: indexesOfObjects(passingTest:) on an empty array: the set and the calls.
import Foundation
import ProbeKit

/// The members of an index set in ascending order.
private func members(_ s: IndexSet) -> [Int] { Array(s) }

func probe_Foundation_NSArray_i9_indexes_empty_array(_ r: Recorder) {
    var calls = 0
    let s = NSArray().indexesOfObjects(passingTest: { _, _, _ in
        calls += 1
        return true
    })
    r.record("members", members(s))
    r.record("calls", calls)
}
