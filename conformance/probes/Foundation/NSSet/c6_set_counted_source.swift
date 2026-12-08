// SPDX-License-Identifier: Apache-2.0
// C6: NSSet(set:) from an NSCountedSet holding a twice: count.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_c6_set_counted_source(_ r: Recorder) {
    let src = cset(["a", "a"])
    let s = NSSet(set: src)
    r.record("count", s.count)
}
