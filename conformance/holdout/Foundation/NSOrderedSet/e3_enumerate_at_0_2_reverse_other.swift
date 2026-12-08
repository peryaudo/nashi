// SPDX-License-Identifier: Apache-2.0
// E3: enumerateObjects(at: [1, 2, 3], options: .reverse) on a, b, c, d.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

private func idx(_ a: [Int]) -> IndexSet { IndexSet(a) }

func probe_Foundation_NSOrderedSet_e3_enumerate_at_0_2_reverse_other(_ r: Recorder) {
    var at: [Int] = []
    oset(["a", "b", "c", "d"]).enumerateObjects(at: idx([1, 2, 3]), options: .reverse) { _, k, _ in at.append(k) }
    r.record("indexes", at)
}
