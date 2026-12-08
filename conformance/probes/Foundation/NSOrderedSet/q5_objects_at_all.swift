// SPDX-License-Identifier: Apache-2.0
// Q5: objects(at:) with [0, 1, 2, 3] on a, b, c, d.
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

private func idx(_ a: [Int]) -> IndexSet { IndexSet(a) }

func probe_Foundation_NSOrderedSet_q5_objects_at_all(_ r: Recorder) {
    let s = oset(["a", "b", "c", "d"])
    r.record("objects", s.objects(at: idx([0, 1, 2, 3])).map { txt($0) })
}
