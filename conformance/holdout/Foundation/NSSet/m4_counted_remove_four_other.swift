// SPDX-License-Identifier: Apache-2.0
// M4: remove(_:) three times on a counted set holding k twice: counter, contains, count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_m4_counted_remove_four_other(_ r: Recorder) {
    let c = cset(["k", "k"])
    for _ in 0..<3 { c.remove(str("k")) }
    r.record("count_for_k", c.count(for: "k"))
    r.record("contains", c.contains("k"))
    r.record("count", c.count)
}
