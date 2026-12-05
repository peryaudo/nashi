// SPDX-License-Identifier: Apache-2.0
// I9: indexesOfObjects(passingTest:) answering true throughout and setting the stop flag on its third call: the set and the calls.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The members of an index set in ascending order.
private func members(_ s: IndexSet) -> [Int] { Array(s) }

func probe_Foundation_NSArray_i9_indexes_stop_third(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5, 6])
    var calls = 0
    let s = a.indexesOfObjects(passingTest: { _, _, stop in
        calls += 1
        if calls == 3 { stop.pointee = true }
        return true
    })
    r.record("members", members(s))
    r.record("calls", calls)
}
