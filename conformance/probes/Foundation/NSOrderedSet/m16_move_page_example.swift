// SPDX-License-Identifier: Apache-2.0
// M16: moveObjects(at: [1, 3], to: 2) on a, b, c, d, e (the page example).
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

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

private func idx(_ a: [Int]) -> IndexSet { IndexSet(a) }

func probe_Foundation_NSOrderedSet_m16_move_page_example(_ r: Recorder) {
    let m = mset(["a", "b", "c", "d", "e"])
    m.moveObjects(at: idx([1, 3]), to: 2)
    r.record("members", mem(m))
}
