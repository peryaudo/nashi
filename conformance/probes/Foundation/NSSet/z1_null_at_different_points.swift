// SPDX-License-Identifier: Apache-2.0
// Z1: two NSNull() kept in constants made at different points of the probe: identical.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_z1_null_at_different_points(_ r: Recorder) {
    let a = NSNull()
    let s = sset(["a", "b", "c"])
    let n = s.count
    let b = NSNull()
    r.record("count", n)
    r.record("identical", a === b)
}
