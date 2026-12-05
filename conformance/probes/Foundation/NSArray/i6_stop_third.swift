// SPDX-License-Identifier: Apache-2.0
// I6: indexOfObject(passingTest:) answering false throughout and setting the stop flag on its third call: calls.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_i6_stop_third(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5])
    var calls = 0
    let i = a.indexOfObject(passingTest: { _, _, stop in
        calls += 1
        if calls == 3 { stop.pointee = true }
        return false
    })
    r.record("not_found", i == NSNotFound)
    r.record("calls", calls)
}
