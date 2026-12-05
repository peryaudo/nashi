// SPDX-License-Identifier: Apache-2.0
// I7: indexOfObject(at: {0, 1, 2, 3}, options: .reverse, passingTest:) with the test even: the result and the indexes handed over.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_i7_at_options_reverse(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5])
    var seen: [Int] = []
    let i = a.indexOfObject(at: IndexSet([0, 1, 2, 3]), options: .reverse, passingTest: { x, idx, _ in
        seen.append(idx)
        return (x as! NSNumber).intValue % 2 == 0
    })
    r.record("index", found(i))
    r.record("indexes", seen)
}
