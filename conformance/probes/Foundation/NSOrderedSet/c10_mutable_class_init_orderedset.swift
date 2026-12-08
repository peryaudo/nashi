// SPDX-License-Identifier: Apache-2.0
// C10: the class and mutability of NSMutableOrderedSet(orderedSet: oset(["a", "b"])).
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

func probe_Foundation_NSOrderedSet_c10_mutable_class_init_orderedset(_ r: Recorder) {
    let m = NSMutableOrderedSet(orderedSet: oset(["a", "b"]))
    r.record("is_mutable", m.isKind(of: NSMutableOrderedSet.self))
    m.add("z")
    r.record("last", m.lastObject.map { txt($0) } ?? "")
}
