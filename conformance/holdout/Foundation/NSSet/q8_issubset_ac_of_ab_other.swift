// SPDX-License-Identifier: Apache-2.0
// Q8: isSubset(of:) of {x, q} of [x, y, z].
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_q8_issubset_ac_of_ab_other(_ r: Recorder) {
    let s = sset(["x", "q"])
    let o: Set<AnyHashable> = ["x", "y", "z"]
    r.record("subset", s.isSubset(of: o))
}
