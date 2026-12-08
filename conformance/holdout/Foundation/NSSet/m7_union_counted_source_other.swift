// SPDX-License-Identifier: Apache-2.0
// M7: union of a counted set holding k twice on a counted set holding k once: the counter.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_m7_union_counted_source_other(_ r: Recorder) {
    let c = cset(["k"])
    let o = cset(["k", "k"])
    c.union(o as! Set<AnyHashable>)
    r.record("count_for_k", c.count(for: "k"))
}
