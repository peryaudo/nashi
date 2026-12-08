// SPDX-License-Identifier: Apache-2.0
// Q3: isEqual(_:) of a counted set holding a twice against the NSSet a.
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

func probe_Foundation_NSSet_q3_counted_aa_vs_set(_ r: Recorder) {
    let a = cset(["a", "a"])
    let b = sset(["a"])
    r.record("equal", a.isEqual(b))
}
