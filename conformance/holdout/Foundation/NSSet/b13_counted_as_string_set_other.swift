// SPDX-License-Identifier: Apache-2.0
// B13: a counted set holding m twice and n once cast as! Set<String>: count.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_b13_counted_as_string_set_other(_ r: Recorder) {
    let c = cset(["m", "m", "n"])
    let x = c as! Set<String>
    r.record("count", x.count)
}
