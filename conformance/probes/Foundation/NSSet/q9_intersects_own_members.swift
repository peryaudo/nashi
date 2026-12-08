// SPDX-License-Identifier: Apache-2.0
// Q9: intersects(_:) of a set with its own members.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_q9_intersects_own_members(_ r: Recorder) {
    let s = sset(["a", "b"])
    r.record("intersects", s.intersects(s as! Set<AnyHashable>))
}
