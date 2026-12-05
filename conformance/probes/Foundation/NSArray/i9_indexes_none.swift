// SPDX-License-Identifier: Apache-2.0
// I9: indexesOfObjects(passingTest:) with a test nothing passes: the count of the set.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_i9_indexes_none(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5, 6])
    r.record("count", a.indexesOfObjects(passingTest: { _, _, _ in false }).count)
}
