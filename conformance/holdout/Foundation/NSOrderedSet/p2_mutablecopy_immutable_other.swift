// SPDX-License-Identifier: Apache-2.0
// P2: mutableCopy() of an NSOrderedSet x, y, z: identity and mutability.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_p2_mutablecopy_immutable_other(_ r: Recorder) {
    let s = oset(["x", "y", "z"])
    let c = s.mutableCopy() as AnyObject
    r.record("same", c === s)
    r.record("is_mutable", c is NSMutableOrderedSet)
}
