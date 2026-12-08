// SPDX-License-Identifier: Apache-2.0
// K10: whether union(_:) builds with an NSSet variable without a cast; the count after.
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

func probe_Foundation_NSSet_k10_union_nsset_plain(_ r: Recorder) {
    let m = mset(["a"])
    let o: NSSet = sset(["b"])
    m.union(o)
    r.record("count", m.count)
}
