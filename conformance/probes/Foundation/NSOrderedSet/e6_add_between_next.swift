// SPDX-License-Identifier: Apache-2.0
// E6: add(_:) between two nextObject() of an objectEnumerator() (may end the process).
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

func probe_Foundation_NSOrderedSet_e6_add_between_next(_ r: Recorder) {
    let m = mset(["a", "b"])
    let e = m.objectEnumerator()
    var seen: [String] = []
    if let x = e.nextObject() { seen.append(txt(x)) }
    m.add("z")
    while let x = e.nextObject() { seen.append(txt(x)) }
    r.record("seen", seen)
}
