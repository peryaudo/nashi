// SPDX-License-Identifier: Apache-2.0
// L7: count(for:) of a member added five times.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_l7_added_three_times_other(_ r: Recorder) {
    let c = cset(["q", "q", "q", "q", "q", "r"])
    r.record("count_for_q", c.count(for: "q"))
}
