// SPDX-License-Identifier: Apache-2.0
// A2: the Swift array read before add and remove: count and members after both.
import Foundation
import ProbeKit

/// The text of a member: a string as it is, a number as its integer.
private func txt(_ x: Any) -> String {
    if let s = x as? String { return s }
    if let n = x as? NSNumber { return "\(n.intValue)" }
    return "?"
}

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

func probe_Foundation_NSOrderedSet_a2_array_after_changes(_ r: Recorder) {
    let m = mset(["a", "b", "c"])
    let arr = m.array
    m.add("d")
    m.removeObject(at: 0)
    r.record("count", arr.count)
    r.record("members", arr.map { txt($0) })
}
