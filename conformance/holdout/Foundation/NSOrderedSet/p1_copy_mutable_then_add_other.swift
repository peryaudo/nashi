// SPDX-License-Identifier: Apache-2.0
// P1: the count of copy() of x, y, z after the receiver gains two members.
import Foundation
import ProbeKit

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

func probe_Foundation_NSOrderedSet_p1_copy_mutable_then_add_other(_ r: Recorder) {
    let m = mset(["x", "y", "z"])
    let c = m.copy() as! NSOrderedSet
    m.add("w"); m.add("v")
    r.record("count", c.count)
}
