// SPDX-License-Identifier: Apache-2.0
// E1: enumerateObjects(_:) with the stop flag set on the call for index 1: the number of calls.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e1_enumerate_stop_at_1(_ r: Recorder) {
    let a = strs(["a", "b", "c", "d", "e"])
    var calls = 0
    a.enumerateObjects({ _, i, stop in
        calls += 1
        if i == 1 { stop.pointee = true }
    })
    r.record("calls", calls)
}
