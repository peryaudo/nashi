// SPDX-License-Identifier: Apache-2.0
// L8: contains and member on a counted set holding a three times.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_l8_counted_contains_member(_ r: Recorder) {
    let c = cset(["a", "a", "a"])
    r.record("contains", c.contains("a"))
    r.record("member", c.member("a") as? String)
}
