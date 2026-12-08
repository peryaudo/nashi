// SPDX-License-Identifier: Apache-2.0
// Q3: firstObject and lastObject of x, y, z, w.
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

func probe_Foundation_NSOrderedSet_q3_first_last_three_other(_ r: Recorder) {
    let s = oset(["x", "y", "z", "w"])
    r.record("first", s.firstObject.map { txt($0) } ?? "nil")
    r.record("last", s.lastObject.map { txt($0) } ?? "nil")
}
