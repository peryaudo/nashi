// SPDX-License-Identifier: Apache-2.0
// C6: init(set:) of a Swift set of x, y, z, w: count and the members sorted.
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

func probe_Foundation_NSOrderedSet_c6_set_count_and_sorted_other(_ r: Recorder) {
    let s = NSOrderedSet(set: Set<AnyHashable>(["x", "y", "z", "w"]))
    r.record("count", s.count)
    r.record("sorted", mem(s).sorted())
}
