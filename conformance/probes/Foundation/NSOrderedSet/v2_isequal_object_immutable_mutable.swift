// SPDX-License-Identifier: Apache-2.0
// V2: isEqual(_:) between an NSOrderedSet and an NSMutableOrderedSet a, b.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

func probe_Foundation_NSOrderedSet_v2_isequal_object_immutable_mutable(_ r: Recorder) {
    let x = oset(["a", "b"]), y = mset(["a", "b"])
    r.record("isEqual", x.isEqual(y))
    r.record("operator", x == y)
}
