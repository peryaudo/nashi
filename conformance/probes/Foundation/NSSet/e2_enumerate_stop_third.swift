// SPDX-License-Identifier: Apache-2.0
// E2: enumerateObjects(_:) with the stop flag set in the third call, on a set of five: calls.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSSet_e2_enumerate_stop_third(_ r: Recorder) {
    let s = nset([1, 2, 3, 4, 5])
    var calls = 0
    s.enumerateObjects { _, stop in
        calls += 1
        if calls == 3 { stop.pointee = true }
    }
    r.record("calls", calls)
}
