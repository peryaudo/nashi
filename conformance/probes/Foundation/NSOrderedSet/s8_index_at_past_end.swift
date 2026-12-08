// SPDX-License-Identifier: Apache-2.0
// S8: index(ofObjectAt:) over [1, 10] on four members (may end the process).
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

private func idx(_ a: [Int]) -> IndexSet { IndexSet(a) }

func probe_Foundation_NSOrderedSet_s8_index_at_past_end(_ r: Recorder) {
    let s = oset(["a", "b", "c", "d"])
    var seen: [Int] = []
    _ = s.index(ofObjectAt: idx([1, 10]), options: [], passingTest: { _, k, _ in
        seen.append(k)
        return false
    })
    r.record("seen", seen)
}
