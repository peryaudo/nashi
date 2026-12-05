// SPDX-License-Identifier: Apache-2.0
// I5: indexOfObject(passingTest:) with a test nothing passes: whether NSNotFound.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_i5_passing_none(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5])
    r.record("not_found", a.indexOfObject(passingTest: { _, _, _ in false }) == NSNotFound)
}
