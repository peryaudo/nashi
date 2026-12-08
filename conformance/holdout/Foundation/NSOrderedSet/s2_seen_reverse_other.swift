// SPDX-License-Identifier: Apache-2.0
// S2: the indexes the block sees with .reverse on five members.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_s2_seen_reverse_other(_ r: Recorder) {
    let s = oset(["a", "b", "c", "d", "e"])
    var seen: [Int] = []
    let i = s.index(.reverse, ofObjectPassingTest: { x, k, _ in
        seen.append(k)
        return false
    })
    r.record("seen", seen)
    r.record("index", i)
}
