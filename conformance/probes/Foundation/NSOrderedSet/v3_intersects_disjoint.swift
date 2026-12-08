// SPDX-License-Identifier: Apache-2.0
// V3: intersects(_:) a, b with c, d.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v3_intersects_disjoint(_ r: Recorder) {
    let x = oset(["a","b"]), y = oset(["c","d"])
    r.record("intersects", x.intersects(y))
}
