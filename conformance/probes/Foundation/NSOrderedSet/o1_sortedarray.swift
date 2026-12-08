// SPDX-License-Identifier: Apache-2.0
// O1: sortedArray(comparator:) on c, a, b: the array and the receiver afterwards.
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

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

/// String order.
private func strcmp(_ a: Any, _ b: Any) -> ComparisonResult {
    let x = txt(a), y = txt(b)
    return x < y ? .orderedAscending : (x == y ? .orderedSame : .orderedDescending)
}

func probe_Foundation_NSOrderedSet_o1_sortedarray(_ r: Recorder) {
    let s = oset(["c", "a", "b"])
    r.record("sorted", s.sortedArray(comparator: strcmp).map { txt($0) })
    r.record("receiver", mem(s))
}
