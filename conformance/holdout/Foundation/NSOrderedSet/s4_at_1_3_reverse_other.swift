// SPDX-License-Identifier: Apache-2.0
// S4: index(ofObjectAt: [0, 2, 3], options: .reverse) on a, b, c, d.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

private func idx(_ a: [Int]) -> IndexSet { IndexSet(a) }

func probe_Foundation_NSOrderedSet_s4_at_1_3_reverse_other(_ r: Recorder) {
    var seen: [Int] = []
    _ = oset(["a", "b", "c", "d"]).index(ofObjectAt: idx([0, 2, 3]), options: .reverse, passingTest: { _, k, _ in seen.append(k); return false })
    r.record("seen", seen)
}
