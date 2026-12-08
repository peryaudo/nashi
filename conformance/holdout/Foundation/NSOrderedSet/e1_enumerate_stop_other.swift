// SPDX-License-Identifier: Apache-2.0
// E1: enumerateObjects(_:) with the stop flag at index 2 on a, b, c, d.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_e1_enumerate_stop_other(_ r: Recorder) {
    var calls = 0
    oset(["a", "b", "c", "d"]).enumerateObjects { _, k, stop in
        calls += 1
        if k == 2 { stop.pointee = true }
    }
    r.record("calls", calls)
}
