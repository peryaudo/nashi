// SPDX-License-Identifier: Apache-2.0
// M9: removeObjects(in: (3, 2)) on a, b, c, d (may end the process).
import Foundation
import ProbeKit

/// The text of a member: a string as it is, a number as its integer.
private func txt(_ x: Any) -> String {
    if let s = x as? String { return s }
    if let n = x as? NSNumber { return "\(n.intValue)" }
    return "?"
}

/// The members of an ordered set read by index, as text.
private func mem(_ s: NSOrderedSet) -> [String] { (0..<s.count).map { txt(s.object(at: $0)) } }

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

private func rng(_ l: Int, _ n: Int) -> NSRange { NSRange(location: l, length: n) }

func probe_Foundation_NSOrderedSet_m9_remove_objects_in_range_past_end(_ r: Recorder) {
    let m = mset(["a", "b", "c", "d"])
    m.removeObjects(in: rng(3, 2))
    r.record("members", mem(m))
}
