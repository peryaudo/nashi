// SPDX-License-Identifier: Apache-2.0
// I7: indexOfObject(at:) with an empty set: whether NSNotFound, and the calls.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_i7_at_empty_set(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5])
    var calls = 0
    let i = a.indexOfObject(at: IndexSet(), options: [], passingTest: { _, _, _ in
        calls += 1
        return true
    })
    r.record("not_found", i == NSNotFound)
    r.record("calls", calls)
}
