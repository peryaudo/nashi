// SPDX-License-Identifier: Apache-2.0
// M1: add(NSNull()): count and contains.
import Foundation
import ProbeKit

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

func probe_Foundation_NSSet_m1_add_null(_ r: Recorder) {
    let m = mset(["a"])
    m.add(NSNull())
    r.record("count", m.count)
    r.record("contains_null", m.contains(NSNull()))
}
