// SPDX-License-Identifier: Apache-2.0
// T6: whether description of an NSMutableSet of one string equals that of the NSSet of it; the text.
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

func probe_Foundation_NSSet_t6_mutable_vs_immutable(_ r: Recorder) {
    let m = mset(["a"])
    r.record("equal", m.description == sset(["a"]).description)
    r.record("text", m.description)
}
