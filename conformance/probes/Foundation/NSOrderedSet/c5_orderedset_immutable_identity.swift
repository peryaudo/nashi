// SPDX-License-Identifier: Apache-2.0
// C5: whether init(orderedSet:) of an immutable set is the same object.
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

/// Whether two objects are the same object.
private func same(_ a: Any?, _ b: AnyObject) -> Bool { (a as AnyObject?) === b }

func probe_Foundation_NSOrderedSet_c5_orderedset_immutable_identity(_ r: Recorder) {
    let src = oset(["a", "b"])
    let s = NSOrderedSet(orderedSet: src)
    r.record("same", same(s, src))
    r.record("members", mem(s))
}
