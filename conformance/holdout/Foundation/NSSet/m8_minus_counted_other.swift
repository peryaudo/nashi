// SPDX-License-Identifier: Apache-2.0
// M8: minus([m]) on a counted set holding m twice: counter and contains.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_m8_minus_counted_other(_ r: Recorder) {
    let c = cset(["m", "m"])
    c.minus(["m"])
    r.record("count_for_m", c.count(for: "m"))
    r.record("contains", c.contains("m"))
}
