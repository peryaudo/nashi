// SPDX-License-Identifier: Apache-2.0
// I9: indexesOfObjects(passingTest:) on 1 to 6 with the test even.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The members of an index set in ascending order.
private func members(_ s: IndexSet) -> [Int] { Array(s) }

func probe_Foundation_NSArray_i9_indexes_even(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5, 6])
    r.record("members", members(a.indexesOfObjects(passingTest: { x, _, _ in (x as! NSNumber).intValue % 2 == 0 })))
}
