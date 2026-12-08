// SPDX-License-Identifier: Apache-2.0
// P2: mutableCopy() of x, y: adding to the copy leaves the receiver alone.
import Foundation
import ProbeKit

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

func probe_Foundation_NSOrderedSet_p2_mutablecopy_mutable_other(_ r: Recorder) {
    let s = mset(["x", "y"])
    let c = s.mutableCopy() as! NSMutableOrderedSet
    c.add("z")
    r.record("receiver_count", s.count)
    r.record("copy_count", c.count)
}
