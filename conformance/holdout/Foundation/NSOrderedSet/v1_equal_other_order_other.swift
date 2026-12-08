// SPDX-License-Identifier: Apache-2.0
// V1: isEqual(to:) p, q, r with r, q, p.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v1_equal_other_order_other(_ r: Recorder) {
    let x = oset(["p","q","r"]), y = oset(["r","q","p"])
    r.record("equal", x.isEqual(to: y))
}
