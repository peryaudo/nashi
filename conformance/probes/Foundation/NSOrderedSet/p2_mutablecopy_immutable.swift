// SPDX-License-Identifier: Apache-2.0
// P2: mutableCopy() of an NSOrderedSet: identity, mutability, and whether adding leaves the receiver alone.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_p2_mutablecopy_immutable(_ r: Recorder) {
    let s = oset(["a", "b"])
    let c = s.mutableCopy() as AnyObject
    r.record("same", c === s)
    r.record("is_mutable", c.isKind(of: NSMutableOrderedSet.self))
    if let m = c as? NSMutableOrderedSet { m.add("c") }
    r.record("receiver_count", s.count)
}
