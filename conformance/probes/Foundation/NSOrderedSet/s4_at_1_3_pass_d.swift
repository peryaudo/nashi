// SPDX-License-Identifier: Apache-2.0
// S4: index(ofObjectAt:) over [1, 3], a block that passes "d".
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

private func idx(_ a: [Int]) -> IndexSet { IndexSet(a) }

func probe_Foundation_NSOrderedSet_s4_at_1_3_pass_d(_ r: Recorder) {
    let s = oset(["a", "b", "c", "d"])
    var seen: [Int] = []
    let i = s.index(ofObjectAt: idx([1, 3]), options: [], passingTest: { x, k, _ in
        seen.append(k)
        return txt(x) == "d"
    })
    r.record("seen", seen)
    r.record("index", i)
    r.record("not_found", i == NSNotFound)
}
