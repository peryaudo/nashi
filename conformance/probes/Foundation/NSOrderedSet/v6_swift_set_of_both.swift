// SPDX-License-Identifier: Apache-2.0
// V6: the count of a Swift Set holding an NSOrderedSet and an equal NSMutableOrderedSet.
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

func probe_Foundation_NSOrderedSet_v6_swift_set_of_both(_ r: Recorder) {
    let x = oset(["a", "b"]), y = mset(["a", "b"])
    var z = Set<NSOrderedSet>()
    z.insert(x)
    z.insert(y)
    r.record("count", z.count)
}
