// SPDX-License-Identifier: Apache-2.0
// Q2: isEqual(_:) of the NSSet a, b with an NSArray of the same members.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_q2_isequal_array_same(_ r: Recorder) {
    let s = sset(["a", "b"])
    let o: Any? = NSArray(array: [str("a"), str("b")])
    r.record("equal", s.isEqual(o))
}
