// SPDX-License-Identifier: Apache-2.0
// P1: the count of copy() of a mutable set after the receiver gains a member.
import Foundation
import ProbeKit

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

func probe_Foundation_NSOrderedSet_p1_copy_mutable_then_add(_ r: Recorder) {
    let m = mset(["a", "b"])
    let c = m.copy() as! NSOrderedSet
    m.add("c")
    r.record("count", c.count)
}
