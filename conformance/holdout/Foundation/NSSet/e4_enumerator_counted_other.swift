// SPDX-License-Identifier: Apache-2.0
// E4: objectEnumerator() on a counted set holding g twice and h once: the number of answers.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_e4_enumerator_counted_other(_ r: Recorder) {
    let c = cset(["g", "g", "h"])
    let e = c.objectEnumerator()
    var n = 0
    while e.nextObject() != nil { n += 1 }
    r.record("answers", n)
}
