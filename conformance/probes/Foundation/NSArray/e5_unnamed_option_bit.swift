// SPDX-License-Identifier: Apache-2.0
// E5: enumerateObjects(options: NSEnumerationOptions(rawValue: 1 << 20)) on the strings a to e: calls and indexes in order.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e5_unnamed_option_bit(_ r: Recorder) {
    let a = strs(["a", "b", "c", "d", "e"])
    var indexes: [Int] = []
    a.enumerateObjects(options: NSEnumerationOptions(rawValue: 1 << 20), using: { _, i, _ in
        indexes.append(i)
    })
    r.record("calls", indexes.count)
    r.record("indexes", indexes)
}
