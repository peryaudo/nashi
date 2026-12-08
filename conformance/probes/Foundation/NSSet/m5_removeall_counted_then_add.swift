// SPDX-License-Identifier: Apache-2.0
// M5: removeAllObjects() on a counted set holding a three times, then add(a): the counter.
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

func probe_Foundation_NSSet_m5_removeall_counted_then_add(_ r: Recorder) {
    let c = cset(["a", "a", "a"])
    c.removeAllObjects()
    c.add(str("a"))
    r.record("count_for_a", c.count(for: "a"))
}
