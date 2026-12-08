// SPDX-License-Identifier: Apache-2.0
// K10: whether union(_:) builds with an NSSet variable given with as Set<AnyHashable>; the count after.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

func probe_Foundation_NSSet_k10_union_nsset_as(_ r: Recorder) {
    let m = mset(["a"])
    let o: NSSet = sset(["b"])
    m.union(o as Set<AnyHashable>)
    r.record("count", m.count)
}
