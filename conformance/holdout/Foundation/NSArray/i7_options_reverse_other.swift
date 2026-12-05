// SPDX-License-Identifier: Apache-2.0
// I7: indexOfObject(options: .reverse, passingTest:) on 1 to 7 with the test multiple of 3: the result and the indexes handed over.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_i7_options_reverse_other(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5, 6, 7])
    var seen: [Int] = []
    let i = a.indexOfObject(options: .reverse, passingTest: { x, idx, _ in
        seen.append(idx)
        return (x as! NSNumber).intValue % 3 == 0
    })
    r.record("index", found(i))
    r.record("indexes", seen)
}
