// SPDX-License-Identifier: Apache-2.0
// Q4: object(at:) at 0 and count - 1 of a, b, c.
import Foundation
import ProbeKit

/// The text of a member: a string as it is, a number as its integer.
private func txt(_ x: Any) -> String {
    if let s = x as? String { return s }
    if let n = x as? NSNumber { return "\(n.intValue)" }
    return "?"
}

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_q4_object_at_ends(_ r: Recorder) {
    let s = oset(["a", "b", "c"])
    r.record("first", txt(s.object(at: 0)))
    r.record("last", txt(s.object(at: s.count - 1)))
}
