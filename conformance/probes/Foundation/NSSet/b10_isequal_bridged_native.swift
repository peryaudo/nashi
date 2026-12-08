// SPDX-License-Identifier: Apache-2.0
// B10: isEqual(_:) in both directions between a bridged Swift set and an NSSet made with init(array:).
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_b10_isequal_bridged_native(_ r: Recorder) {
    let v: Set<String> = ["a", "b"]
    let b = v as NSSet
    let n = sset(["a", "b"])
    r.record("bridged_equals_native", b.isEqual(n))
    r.record("native_equals_bridged", n.isEqual(b))
}
