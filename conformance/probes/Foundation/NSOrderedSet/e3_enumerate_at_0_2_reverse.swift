// SPDX-License-Identifier: Apache-2.0
// E3: enumerateObjects(at: [0, 2], options: .reverse): the indexes in order.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

private func idx(_ a: [Int]) -> IndexSet { IndexSet(a) }

func probe_Foundation_NSOrderedSet_e3_enumerate_at_0_2_reverse(_ r: Recorder) {
    let s = oset(["a", "b", "c", "d"])
    var at: [Int] = []
    s.enumerateObjects(at: idx([0, 2]), options: .reverse) { _, k, _ in at.append(k) }
    r.record("indexes", at)
}
