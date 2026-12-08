// SPDX-License-Identifier: Apache-2.0
// V1: isEqual(to:) a, b with a, b.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v1_equal_same_order(_ r: Recorder) {
    let x = oset(["a","b"]), y = oset(["a","b"])
    r.record("equal", x.isEqual(to: y))
}
