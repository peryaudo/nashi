// SPDX-License-Identifier: Apache-2.0
// E5: for-in over a, b, c.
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

func probe_Foundation_NSOrderedSet_e5_for_in(_ r: Recorder) {
    var got: [String] = []
    for x in oset(["a", "b", "c"]) { got.append(txt(x)) }
    r.record("members", got)
}
