// SPDX-License-Identifier: Apache-2.0
// E7: underestimatedCount of a mutable set of three.
import Foundation
import ProbeKit

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

func probe_Foundation_NSSet_e7_underestimated_mutable_three(_ r: Recorder) {
    r.record("value", mset(["a", "b", "c"]).underestimatedCount)
}
