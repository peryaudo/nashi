// SPDX-License-Identifier: Apache-2.0
// Q2: isEqual(_:) of the NSSet p with an NSArray of p.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_q2_isequal_array_same_other(_ r: Recorder) {
    let s = sset(["p"])
    r.record("equal", s.isEqual(NSArray(array: [str("p")])))
}
