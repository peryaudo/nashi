// SPDX-License-Identifier: Apache-2.0
// R3: whether reversed.reversed of w, x, y, z is equal to the receiver.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_r3_reversed_twice_equal_other(_ r: Recorder) {
    let s = oset(["w", "x", "y", "z"])
    r.record("equal", s.reversed.reversed.isEqual(to: s))
}
