// SPDX-License-Identifier: Apache-2.0
// M17: exchangeObject(at: 0, withObjectAt: 3) on a, b, c (may end the process).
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

func probe_Foundation_NSOrderedSet_m17_exchange_past_end(_ r: Recorder) {
    let m = mset(["a", "b", "c"])
    m.exchangeObject(at: 0, withObjectAt: 3)
    r.record("members", mem(m))
}
