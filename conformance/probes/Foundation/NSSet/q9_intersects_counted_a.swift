// SPDX-License-Identifier: Apache-2.0
// Q9: intersects(_:) of cset(["a", "a"]) with ["a"].
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_q9_intersects_counted_a(_ r: Recorder) {
    let s = cset(["a", "a"])
    let o: Set<AnyHashable> = ["a"]
    r.record("intersects", s.intersects(o))
}
