// SPDX-License-Identifier: Apache-2.0
// Q2: == of an NSSet with an NSMutableSet of the same members.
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

func probe_Foundation_NSSet_q2_eq_mutable_same(_ r: Recorder) {
    let s = sset(["a", "b"])
    let m = mset(["a", "b"])
    r.record("eq", s == m)
}
