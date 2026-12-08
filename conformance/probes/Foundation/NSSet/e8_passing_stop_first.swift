// SPDX-License-Identifier: Apache-2.0
// E8: objects(passingTest:) with the stop flag set in the first call and true answered: count and calls.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSSet_e8_passing_stop_first(_ r: Recorder) {
    let s = nset([1, 2, 3, 4, 5, 6])
    var calls = 0
    let o = s.objects(passingTest: { _, stop in
        calls += 1
        stop.pointee = true
        return true
    })
    r.record("count", o.count)
    r.record("calls", calls)
}
