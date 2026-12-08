// SPDX-License-Identifier: Apache-2.0
// S5: the indexes the block of indexes(ofObjectsAt: [0, 1, 3]) gets.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

private func idx(_ a: [Int]) -> IndexSet { IndexSet(a) }

func probe_Foundation_NSOrderedSet_s5_indexes_at_seen(_ r: Recorder) {
    let s = oset(["a", "b", "c", "d"])
    var seen: [Int] = []
    _ = s.indexes(ofObjectsAt: idx([0, 1, 3]), options: [], passingTest: { _, k, _ in
        seen.append(k)
        return false
    })
    r.record("seen", seen)
}
