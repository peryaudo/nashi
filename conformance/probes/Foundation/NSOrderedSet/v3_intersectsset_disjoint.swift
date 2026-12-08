// SPDX-License-Identifier: Apache-2.0
// V3: intersectsSet(_:) of a, b with the Swift set ["z"].
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v3_intersectsset_disjoint(_ r: Recorder) {
    let s: Set<AnyHashable> = Set<AnyHashable>(["z"] as [String])
    r.record("intersects", oset(["a", "b"]).intersectsSet(s))
}
