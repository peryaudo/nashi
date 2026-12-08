// SPDX-License-Identifier: Apache-2.0
// A3: whether `m.array as NSArray` is an NSMutableArray.
import Foundation
import ProbeKit

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

func probe_Foundation_NSOrderedSet_a3_array_view_kind(_ r: Recorder) {
    let m = mset(["a", "b"])
    r.record("is_mutable", (m.array as NSArray).isKind(of: NSMutableArray.self))
}
