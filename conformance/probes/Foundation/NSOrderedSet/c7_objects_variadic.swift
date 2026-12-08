// SPDX-License-Identifier: Apache-2.0
// C7: init(objects:) with a, b, a.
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

func probe_Foundation_NSOrderedSet_c7_objects_variadic(_ r: Recorder) {
    let s = NSOrderedSet(objects: "a", "b", "a")
    r.record("members", mem(s))
    r.record("as_init_array", mem(s) == mem(oset(["a", "b", "a"])))
}
