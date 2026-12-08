// SPDX-License-Identifier: Apache-2.0
// P1: copy() of an NSOrderedSet x, y, z: identity.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_p1_copy_immutable_other(_ r: Recorder) {
    let s = oset(["x", "y", "z"])
    r.record("same", (s.copy() as AnyObject) === s)
}
