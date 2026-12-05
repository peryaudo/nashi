// SPDX-License-Identifier: Apache-2.0
// E2: enumerateObjects(options: .reverse) with the stop flag set on the first call: calls and the index handed over.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e2_reverse_stop_first(_ r: Recorder) {
    let a = strs(["a", "b", "c", "d", "e"])
    var indexes: [Int] = []
    a.enumerateObjects(options: .reverse, using: { _, i, stop in
        indexes.append(i)
        stop.pointee = true
    })
    r.record("indexes", indexes)
}
