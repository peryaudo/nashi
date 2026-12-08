// SPDX-License-Identifier: Apache-2.0
// Q4: whether hash of a counted set holding b three times equals that of the NSSet b.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_q4_hash_counted_vs_set_other(_ r: Recorder) {
    r.record("equal", cset(["b", "b", "b"]).hash == sset(["b"]).hash)
}
