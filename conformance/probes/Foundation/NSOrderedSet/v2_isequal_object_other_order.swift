// SPDX-License-Identifier: Apache-2.0
// V2: isEqual(_:) and == between a, b and b, a.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v2_isequal_object_other_order(_ r: Recorder) {
    let x = oset(["a", "b"]), y = oset(["b", "a"])
    r.record("isEqual", x.isEqual(y))
    r.record("operator", x == y)
}
