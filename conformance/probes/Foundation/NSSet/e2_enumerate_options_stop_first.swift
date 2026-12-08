// SPDX-License-Identifier: Apache-2.0
// E2: enumerateObjects(options: [], using:) with the stop flag set in the first call, on a set of five: calls.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSSet_e2_enumerate_options_stop_first(_ r: Recorder) {
    let s = nset([1, 2, 3, 4, 5])
    var calls = 0
    s.enumerateObjects(options: [], using: { _, stop in
        calls += 1
        if calls == 1 { stop.pointee = true }
    })
    r.record("calls", calls)
}
