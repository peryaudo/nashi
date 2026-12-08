// SPDX-License-Identifier: Apache-2.0
// T6: description of a counted set holding ["a", "a", "a"]: code units.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSSet_t6_counted_three_times(_ r: Recorder) {
    let d = cset(["a", "a", "a"]).description
    r.record("text", d)
    r.record("units", units(d))
}
