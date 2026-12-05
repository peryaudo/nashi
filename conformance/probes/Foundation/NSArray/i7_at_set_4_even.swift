// SPDX-License-Identifier: Apache-2.0
// I7: indexOfObject(at: {4}) with the test even on 1 to 5: whether NSNotFound.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_i7_at_set_4_even(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5])
    r.record("not_found", a.indexOfObject(at: IndexSet([4]), options: [], passingTest: { x, _, _ in (x as! NSNumber).intValue % 2 == 0 }) == NSNotFound)
}
