// SPDX-License-Identifier: Apache-2.0
// I9: indexesOfObjects(passingTest:) on 3, 6, 7, 9, 12 with the test multiple of 3.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The members of an index set in ascending order.
private func members(_ s: IndexSet) -> [Int] { Array(s) }

func probe_Foundation_NSArray_i9_indexes_even_other(_ r: Recorder) {
    let a = nums([3, 6, 7, 9, 12])
    r.record("members", members(a.indexesOfObjects(passingTest: { x, _, _ in (x as! NSNumber).intValue % 3 == 0 })))
}
