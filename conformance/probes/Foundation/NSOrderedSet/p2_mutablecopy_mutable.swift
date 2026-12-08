// SPDX-License-Identifier: Apache-2.0
// P2: mutableCopy() of an NSMutableOrderedSet: identity, mutability, and whether adding leaves the receiver alone.
import Foundation
import ProbeKit

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

func probe_Foundation_NSOrderedSet_p2_mutablecopy_mutable(_ r: Recorder) {
    let s = mset(["a", "b"])
    let c = s.mutableCopy() as AnyObject
    r.record("same", c === s)
    r.record("is_mutable", c.isKind(of: NSMutableOrderedSet.self))
    if let m = c as? NSMutableOrderedSet { m.add("c") }
    r.record("receiver_count", s.count)
}
