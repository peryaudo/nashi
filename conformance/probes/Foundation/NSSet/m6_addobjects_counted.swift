// SPDX-License-Identifier: Apache-2.0
// M6: addObjects(from: [a, a, b]) on a counted set holding a once: the counters.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_m6_addobjects_counted(_ r: Recorder) {
    let c = cset(["a"])
    c.addObjects(from: [str("a"), str("a"), str("b")])
    r.record("count_for_a", c.count(for: "a"))
    r.record("count_for_b", c.count(for: "b"))
}
