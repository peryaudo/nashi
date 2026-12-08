// SPDX-License-Identifier: Apache-2.0
// C5: init(orderedSet:range:copyItems:) over e..j with the range (2, 3).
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

private func rng(_ l: Int, _ n: Int) -> NSRange { NSRange(location: l, length: n) }

func probe_Foundation_NSOrderedSet_c5_orderedset_range_2_3_other(_ r: Recorder) {
    let s = NSOrderedSet(orderedSet: oset(["e", "f", "g", "h", "i", "j"]), range: rng(2, 3), copyItems: false)
    r.record("members", mem(s))
}
