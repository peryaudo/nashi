// SPDX-License-Identifier: Apache-2.0
// R3: whether two reads of reversed of one immutable set are the same object.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_r3_reversed_twice_identity(_ r: Recorder) {
    let s = oset(["a", "b", "c"])
    let x = s.reversed, y = s.reversed
    r.record("same", x === y)
}
