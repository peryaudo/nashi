// SPDX-License-Identifier: Apache-2.0
// E4: reverseObjectEnumerator() on w, x, y, z.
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

func probe_Foundation_NSOrderedSet_e4_reverse_enumerator_other(_ r: Recorder) {
    let s = oset(["w", "x", "y", "z"])
    let e = s.reverseObjectEnumerator()
    var got: [String] = []
    while let x = e.nextObject() { got.append(txt(x)) }
    r.record("members", got)
    r.record("further_nil", e.nextObject() == nil)
}
