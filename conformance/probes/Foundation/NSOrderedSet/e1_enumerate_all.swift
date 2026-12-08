// SPDX-License-Identifier: Apache-2.0
// E1: enumerateObjects(_:) on a, b, c: members and indexes in order.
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

func probe_Foundation_NSOrderedSet_e1_enumerate_all(_ r: Recorder) {
    let s = oset(["a", "b", "c"])
    var seen: [String] = []
    var at: [Int] = []
    s.enumerateObjects { x, k, _ in
        seen.append(txt(x))
        at.append(k)
    }
    r.record("members", seen)
    r.record("indexes", at)
}
