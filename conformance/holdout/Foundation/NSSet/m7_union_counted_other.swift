// SPDX-License-Identifier: Apache-2.0
// M7: union([p]) on a counted set holding p three times: the counter.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_m7_union_counted_other(_ r: Recorder) {
    let c = cset(["p", "p", "p"])
    c.union(["p"])
    r.record("count_for_p", c.count(for: "p"))
}
