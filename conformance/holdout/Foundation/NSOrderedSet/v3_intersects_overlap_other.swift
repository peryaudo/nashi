// SPDX-License-Identifier: Apache-2.0
// V3: intersects(_:) p, q with q, r.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v3_intersects_overlap_other(_ r: Recorder) {
    let x = oset(["p","q"]), y = oset(["q","r"])
    r.record("intersects", x.intersects(y))
}
