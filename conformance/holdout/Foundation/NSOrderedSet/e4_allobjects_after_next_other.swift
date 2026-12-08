// SPDX-License-Identifier: Apache-2.0
// E4: allObjects of an objectEnumerator() on w, x, y, z after two nextObject().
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

func probe_Foundation_NSOrderedSet_e4_allobjects_after_next_other(_ r: Recorder) {
    let e = oset(["w", "x", "y", "z"]).objectEnumerator()
    _ = e.nextObject(); _ = e.nextObject()
    r.record("all", e.allObjects.map { txt($0) })
}
