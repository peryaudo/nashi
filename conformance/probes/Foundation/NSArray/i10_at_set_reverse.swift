// SPDX-License-Identifier: Apache-2.0
// I10: indexesOfObjects(at: {0, 1, 2}, options: .reverse, passingTest:) with the test even: the set and the indexes handed over.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The members of an index set in ascending order.
private func members(_ s: IndexSet) -> [Int] { Array(s) }

func probe_Foundation_NSArray_i10_at_set_reverse(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5, 6])
    var seen: [Int] = []
    let s = a.indexesOfObjects(at: IndexSet([0, 1, 2]), options: .reverse, passingTest: { x, idx, _ in
        seen.append(idx)
        return (x as! NSNumber).intValue % 2 == 0
    })
    r.record("members", members(s))
    r.record("indexes", seen)
}
