// SPDX-License-Identifier: Apache-2.0
// B10: isEqual(_:) in both directions between a bridged Swift set of three and an NSSet made with init(array:).
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_b10_isequal_bridged_native_other(_ r: Recorder) {
    let v: Set<String> = ["x", "y", "z"]
    let b = v as NSSet
    let n = sset(["z", "y", "x"])
    r.record("bridged_equals_native", b.isEqual(n))
    r.record("native_equals_bridged", n.isEqual(b))
}
