// SPDX-License-Identifier: Apache-2.0
// C4: init(array:) with an NSSet and an NSMutableSet of the same strings: count (1 when equal as members, 2 when not).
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

func probe_Foundation_NSSet_c4_set_mutable_set(_ r: Recorder) {
    let s = NSSet(array: [sset(["a", "b"]), mset(["a", "b"])])
    r.record("count", s.count)
}
