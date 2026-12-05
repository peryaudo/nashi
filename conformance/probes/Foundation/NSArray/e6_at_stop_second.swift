// SPDX-License-Identifier: Apache-2.0
// E6: enumerateObjects(at: {0, 2, 4}) with the stop flag set on the second call: the calls.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e6_at_stop_second(_ r: Recorder) {
    let a = strs(["a", "b", "c", "d", "e"])
    var calls = 0
    a.enumerateObjects(at: IndexSet([0, 2, 4]), options: [], using: { _, _, stop in
        calls += 1
        if calls == 2 { stop.pointee = true }
    })
    r.record("calls", calls)
}
