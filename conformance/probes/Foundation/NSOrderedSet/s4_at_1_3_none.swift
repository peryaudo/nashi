// SPDX-License-Identifier: Apache-2.0
// S4: index(ofObjectAt:) over [1, 3], the indexes the block gets.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

private func idx(_ a: [Int]) -> IndexSet { IndexSet(a) }

func probe_Foundation_NSOrderedSet_s4_at_1_3_none(_ r: Recorder) {
    let s = oset(["a", "b", "c", "d"])
    var seen: [Int] = []
    let i = s.index(ofObjectAt: idx([1, 3]), options: [], passingTest: { x, k, _ in
        seen.append(k)
        return false
    })
    r.record("seen", seen)
    r.record("index", i)
    r.record("not_found", i == NSNotFound)
}
