// SPDX-License-Identifier: Apache-2.0
// V1: isEqual(to:) of an NSMutableOrderedSet and an NSOrderedSet, both a, b.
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

func probe_Foundation_NSOrderedSet_v1_equal_mutable_immutable(_ r: Recorder) {
    let x = mset(["a","b"]), y = oset(["a","b"])
    r.record("equal", x.isEqual(to: y))
}
