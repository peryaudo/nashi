// SPDX-License-Identifier: Apache-2.0
// Q9: intersects(_:) of {m, n, o} with [o, p].
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_q9_intersects_ab_bc_other(_ r: Recorder) {
    let s = sset(["m", "n", "o"])
    let o: Set<AnyHashable> = ["o", "p"]
    r.record("intersects", s.intersects(o))
}
