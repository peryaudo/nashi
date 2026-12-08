// SPDX-License-Identifier: Apache-2.0
// E1: enumerateObjects(_:) with the stop flag set at index 1: number of calls.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_e1_enumerate_stop(_ r: Recorder) {
    let s = oset(["a", "b", "c"])
    var calls = 0
    s.enumerateObjects { _, k, stop in
        calls += 1
        if k == 1 { stop.pointee = true }
    }
    r.record("calls", calls)
}
