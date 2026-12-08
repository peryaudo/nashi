// SPDX-License-Identifier: Apache-2.0
// P1: copy() of an NSMutableOrderedSet: identity and mutability.
import Foundation
import ProbeKit

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

func probe_Foundation_NSOrderedSet_p1_copy_mutable(_ r: Recorder) {
    let m = mset(["a", "b"])
    let c = m.copy() as AnyObject
    r.record("same", c === m)
    r.record("is_mutable", c.isKind(of: NSMutableOrderedSet.self))
}
