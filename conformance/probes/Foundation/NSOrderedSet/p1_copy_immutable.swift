// SPDX-License-Identifier: Apache-2.0
// P1: copy() of an NSOrderedSet: identity and mutability.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_p1_copy_immutable(_ r: Recorder) {
    let s = oset(["a", "b"])
    let c = s.copy() as AnyObject
    r.record("same", c === s)
    r.record("is_mutable", c.isKind(of: NSMutableOrderedSet.self))
}
