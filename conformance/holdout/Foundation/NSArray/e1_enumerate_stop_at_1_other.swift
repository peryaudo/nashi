// SPDX-License-Identifier: Apache-2.0
// E1: enumerateObjects(_:) on p to w with the stop flag set on the call for index 4: the number of calls.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e1_enumerate_stop_at_1_other(_ r: Recorder) {
    let a = strs(["p", "q", "r", "s", "t", "u", "v", "w"])
    var calls = 0
    a.enumerateObjects({ _, i, stop in
        calls += 1
        if i == 4 { stop.pointee = true }
    })
    r.record("calls", calls)
}
