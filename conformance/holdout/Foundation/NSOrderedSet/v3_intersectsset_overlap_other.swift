// SPDX-License-Identifier: Apache-2.0
// V3: intersectsSet(_:) of p, q with the Swift set ["q", "w"].
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v3_intersectsset_overlap_other(_ r: Recorder) {
    let s: Set<AnyHashable> = Set<AnyHashable>(["q", "w"] as [String])
    r.record("intersects", oset(["p", "q"]).intersectsSet(s))
}
