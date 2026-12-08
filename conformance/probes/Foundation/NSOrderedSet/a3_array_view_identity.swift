// SPDX-License-Identifier: Apache-2.0
// A3: whether two reads of `m.array as NSArray` are the same object.
import Foundation
import ProbeKit

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

func probe_Foundation_NSOrderedSet_a3_array_view_identity(_ r: Recorder) {
    let m = mset(["a", "b"])
    let x = m.array as NSArray, y = m.array as NSArray
    r.record("same", x === y)
}
