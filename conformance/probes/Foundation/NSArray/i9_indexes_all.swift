// SPDX-License-Identifier: Apache-2.0
// I9: indexesOfObjects(passingTest:) with a test everything passes.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The members of an index set in ascending order.
private func members(_ s: IndexSet) -> [Int] { Array(s) }

func probe_Foundation_NSArray_i9_indexes_all(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5, 6])
    r.record("members", members(a.indexesOfObjects(passingTest: { _, _, _ in true })))
}
