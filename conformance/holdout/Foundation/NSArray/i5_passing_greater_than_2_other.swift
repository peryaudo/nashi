// SPDX-License-Identifier: Apache-2.0
// I5: indexOfObject(passingTest:) on 4, 8, 15, 16, 23 with the test greater than 10: the result, calls and indexes.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_i5_passing_greater_than_2_other(_ r: Recorder) {
    let a = nums([4, 8, 15, 16, 23])
    var seen: [Int] = []
    let i = a.indexOfObject(passingTest: { x, idx, _ in
        seen.append(idx)
        return (x as! NSNumber).intValue > 10
    })
    r.record("index", found(i))
    r.record("indexes", seen)
}
