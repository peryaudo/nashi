// SPDX-License-Identifier: Apache-2.0
// Q4: whether hash of two equal sets, one immutable and one mutable, is equal.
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

func probe_Foundation_NSSet_q4_hash_equal_sets(_ r: Recorder) {
    r.record("equal", sset(["a", "b"]).hash == mset(["a", "b"]).hash)
}
