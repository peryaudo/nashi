// SPDX-License-Identifier: Apache-2.0
// R2: the count of reversed of a mutable x, y, z after two adds.
import Foundation
import ProbeKit

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

func probe_Foundation_NSOrderedSet_r2_reversed_live_or_copy_other(_ r: Recorder) {
    let m = mset(["x", "y", "z"])
    let rev = m.reversed
    m.add("u"); m.add("v")
    r.record("count", rev.count)
}
