// SPDX-License-Identifier: Apache-2.0
// S2: the result with .reverse when b and c pass.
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

func probe_Foundation_NSOrderedSet_s2_reverse_two_pass(_ r: Recorder) {
    let s = oset(["a", "b", "c", "d"])
    var seen: [Int] = []
    let i = s.index(.reverse, ofObjectPassingTest: { x, k, _ in
        seen.append(k)
        return txt(x) == "b" || txt(x) == "c"
    })
    r.record("seen", seen)
    r.record("index", i)
}
