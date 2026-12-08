// SPDX-License-Identifier: Apache-2.0
// S5: indexes(ofObjectsAt: [0, 1, 3]) passing b and d.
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

func probe_Foundation_NSOrderedSet_s5_indexes_at_0_1_3(_ r: Recorder) {
    let s = oset(["a", "b", "c", "d"])
    let ix = s.indexes(ofObjectsAt: idx([0, 1, 3]), options: [], passingTest: { x, _, _ in txt(x) == "b" || txt(x) == "d" })
    r.record("indexes", Array(ix))
    r.record("count", ix.count)
}
