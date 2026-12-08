// SPDX-License-Identifier: Apache-2.0
// M8: intersect([q]) on a counted set holding q twice and r three times: counters and count.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_m8_intersect_counted_other(_ r: Recorder) {
    let c = cset(["q", "q", "r", "r", "r"])
    c.intersect(["q"])
    r.record("count_for_q", c.count(for: "q"))
    r.record("count_for_r", c.count(for: "r"))
    r.record("count", c.count)
}
