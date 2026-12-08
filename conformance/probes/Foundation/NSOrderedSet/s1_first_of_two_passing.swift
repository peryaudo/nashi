// SPDX-License-Identifier: Apache-2.0
// S1: index(ofObjectPassingTest:) with b and c both passing.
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

func probe_Foundation_NSOrderedSet_s1_first_of_two_passing(_ r: Recorder) {
    let s = oset(["a", "b", "c", "d"])
    var calls = 0
    let i = s.index(ofObjectPassingTest: { x, _, _ in
        calls += 1
        return txt(x) == "b" || txt(x) == "c"
    })
    r.record("index", i)
    r.record("not_found", i == NSNotFound)
    r.record("calls", calls)
}
