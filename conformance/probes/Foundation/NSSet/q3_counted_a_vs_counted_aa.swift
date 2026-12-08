// SPDX-License-Identifier: Apache-2.0
// Q3: isEqual(_:) of a counted set holding a once against one holding it twice.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_q3_counted_a_vs_counted_aa(_ r: Recorder) {
    let a = cset(["a"])
    let b = cset(["a", "a"])
    r.record("equal", a.isEqual(b))
}
