// SPDX-License-Identifier: Apache-2.0
// L1: contains(_:) on the set x, y with y (present).
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_l1_contains_present_other(_ r: Recorder) {
    let s = sset(["x", "y"])
    r.record("contains", s.contains(str("y")))
}
