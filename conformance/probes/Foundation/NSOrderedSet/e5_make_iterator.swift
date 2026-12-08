// SPDX-License-Identifier: Apache-2.0
// E5: repeated next() of makeIterator() on a, b, c.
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

func probe_Foundation_NSOrderedSet_e5_make_iterator(_ r: Recorder) {
    var it = oset(["a", "b", "c"]).makeIterator()
    var got: [String] = []
    while let x = it.next() { got.append(txt(x)) }
    r.record("members", got)
    r.record("further_nil", it.next() == nil)
}
