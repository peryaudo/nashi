// SPDX-License-Identifier: Apache-2.0
// C6: whether init(set:) keeps the order the Swift set iterates in.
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

func probe_Foundation_NSOrderedSet_c6_set_order_matches_for_in(_ r: Recorder) {
    let src = Set<AnyHashable>(["a", "b", "c", "d", "e"])
    let s = NSOrderedSet(set: src)
    r.record("same_order", mem(s) == src.map { txt($0) })
}
