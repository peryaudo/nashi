// SPDX-License-Identifier: Apache-2.0
// I7: indexOfObject(at: {0, 1, 2, 3}, options: [], passingTest:) on 1 to 5 with the test even.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_i7_at_options_none(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5])
    r.record("index", found(a.indexOfObject(at: IndexSet([0, 1, 2, 3]), options: [], passingTest: { x, _, _ in (x as! NSNumber).intValue % 2 == 0 })))
}
