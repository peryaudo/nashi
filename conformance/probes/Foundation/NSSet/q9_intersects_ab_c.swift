// SPDX-License-Identifier: Apache-2.0
// Q9: intersects(_:) of sset(["a", "b"]) with ["c"].
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_q9_intersects_ab_c(_ r: Recorder) {
    let s = sset(["a", "b"])
    let o: Set<AnyHashable> = ["c"]
    r.record("intersects", s.intersects(o))
}
