// SPDX-License-Identifier: Apache-2.0
// Q8: isSubset(of:) of cset(["a", "a", "a"]) of ["a"].
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_q8_issubset_counted_of_a(_ r: Recorder) {
    let s = cset(["a", "a", "a"])
    let o: Set<AnyHashable> = ["a"]
    r.record("subset", s.isSubset(of: o))
}
