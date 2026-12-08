// SPDX-License-Identifier: Apache-2.0
// Q2: isEqual(_:) of the NSSet a, b with a set of equal NSMutableStrings.
import Foundation
import ProbeKit

/// An NSMutableString of a Swift string.
private func mstr(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_q2_isequal_mutable_strings(_ r: Recorder) {
    let s = sset(["a", "b"])
    let o: Any? = NSSet(array: [mstr("a"), mstr("b")])
    r.record("equal", s.isEqual(o))
}
