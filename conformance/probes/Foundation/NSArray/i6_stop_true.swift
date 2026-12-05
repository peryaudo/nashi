// SPDX-License-Identifier: Apache-2.0
// I6: indexOfObject(passingTest:) with a block that sets the stop flag and answers true on its first call: result and calls.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_i6_stop_true(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5])
    var calls = 0
    let i = a.indexOfObject(passingTest: { _, _, stop in
        calls += 1
        stop.pointee = true
        return true
    })
    r.record("index", found(i))
    r.record("calls", calls)
}
