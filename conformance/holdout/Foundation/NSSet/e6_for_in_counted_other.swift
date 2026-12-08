// SPDX-License-Identifier: Apache-2.0
// E6: for-in over a counted set holding b twice and c once: the number of elements.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_e6_for_in_counted_other(_ r: Recorder) {
    let c = cset(["b", "b", "c"])
    var n = 0
    for _ in c { n += 1 }
    r.record("elements", n)
}
