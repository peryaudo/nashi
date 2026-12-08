// SPDX-License-Identifier: Apache-2.0
// Q3: isEqual(_:) of the NSSet a, b against a counted set holding a and b once.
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

func probe_Foundation_NSSet_q3_set_vs_counted_ab(_ r: Recorder) {
    let a = sset(["a", "b"])
    let b = cset(["a", "b"])
    r.record("equal", a.isEqual(b))
}
