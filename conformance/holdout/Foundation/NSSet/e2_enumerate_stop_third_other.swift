// SPDX-License-Identifier: Apache-2.0
// E2: enumerateObjects(_:) with the stop flag set in the second call, on a set of seven: calls.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSSet_e2_enumerate_stop_third_other(_ r: Recorder) {
    let s = nset([1, 2, 3, 4, 5, 6, 7])
    var calls = 0
    s.enumerateObjects { _, stop in
        calls += 1
        if calls == 2 { stop.pointee = true }
    }
    r.record("calls", calls)
}
