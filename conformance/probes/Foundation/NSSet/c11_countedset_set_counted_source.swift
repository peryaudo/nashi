// SPDX-License-Identifier: Apache-2.0
// C11: NSCountedSet(set:) given a counted set holding a three times, as! Set<AnyHashable>: the counter of a.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_c11_countedset_set_counted_source(_ r: Recorder) {
    let src = cset(["a", "a", "a"])
    let s = NSCountedSet(set: src as! Set<AnyHashable>)
    r.record("count", s.count)
    r.record("count_for_a", s.count(for: "a"))
}
