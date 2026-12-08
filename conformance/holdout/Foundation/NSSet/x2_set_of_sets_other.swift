// SPDX-License-Identifier: Apache-2.0
// X2: an NSSet made from an array holding an NSSet {p, q} and an NSMutableSet {q, p}: count.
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

func probe_Foundation_NSSet_x2_set_of_sets_other(_ r: Recorder) {
    let s = NSSet(array: [sset(["p", "q"]), mset(["q", "p"])])
    r.record("count", s.count)
}
