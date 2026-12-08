// SPDX-License-Identifier: Apache-2.0
// E2: enumerateObjects(options: .reverse) on a, b, c: the indexes in order.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_e2_enumerate_reverse(_ r: Recorder) {
    let s = oset(["a", "b", "c"])
    var at: [Int] = []
    s.enumerateObjects(options: .reverse) { _, k, _ in at.append(k) }
    r.record("indexes", at)
}
