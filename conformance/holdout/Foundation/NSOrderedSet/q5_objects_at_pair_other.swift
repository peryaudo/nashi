// SPDX-License-Identifier: Apache-2.0
// Q5: objects(at:) with [3, 1] on p, q, r, s.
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

func probe_Foundation_NSOrderedSet_q5_objects_at_pair_other(_ r: Recorder) {
    let s = oset(["p", "q", "r", "s"])
    r.record("objects", s.objects(at: idx([3, 1])).map { txt($0) })
}
