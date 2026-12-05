// SPDX-License-Identifier: Apache-2.0
// I10: indexesOfObjects(at: {0, 1, 2}, options: [], passingTest:) on 1 to 6 with the test even.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The members of an index set in ascending order.
private func members(_ s: IndexSet) -> [Int] { Array(s) }

func probe_Foundation_NSArray_i10_at_set(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5, 6])
    r.record("members", members(a.indexesOfObjects(at: IndexSet([0, 1, 2]), options: [], passingTest: { x, _, _ in (x as! NSNumber).intValue % 2 == 0 })))
}
