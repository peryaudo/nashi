// SPDX-License-Identifier: Apache-2.0
// Q4: whether hash of a mutable set changes when it gets a second member.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

func probe_Foundation_NSSet_q4_hash_mutable_changes(_ r: Recorder) {
    let m = mset(["a"])
    let before = m.hash
    m.add(str("b"))
    r.record("changed", m.hash != before)
}
