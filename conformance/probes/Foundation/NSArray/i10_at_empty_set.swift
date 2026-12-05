// SPDX-License-Identifier: Apache-2.0
// I10: indexesOfObjects(at:) with an empty set: the set and the calls.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The members of an index set in ascending order.
private func members(_ s: IndexSet) -> [Int] { Array(s) }

func probe_Foundation_NSArray_i10_at_empty_set(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5, 6])
    var calls = 0
    let s = a.indexesOfObjects(at: IndexSet(), options: [], passingTest: { _, _, _ in
        calls += 1
        return true
    })
    r.record("members", members(s))
    r.record("calls", calls)
}
