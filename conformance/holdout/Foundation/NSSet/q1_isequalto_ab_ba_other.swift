// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of {x, y, z} with the Swift set [z, y, x].
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_q1_isequalto_ab_ba_other(_ r: Recorder) {
    let s = sset(["x", "y", "z"])
    let o: Set<AnyHashable> = ["z", "y", "x"]
    r.record("equal", s.isEqual(to: o))
}
