// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of sset(["a", "b"]) with the Swift set ["a", "b"].
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_q1_isequalto_ab_ab(_ r: Recorder) {
    let s = sset(["a", "b"])
    let o: Set<AnyHashable> = ["a", "b"]
    r.record("equal", s.isEqual(to: o))
}
