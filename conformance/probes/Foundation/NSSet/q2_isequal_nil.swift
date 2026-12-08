// SPDX-License-Identifier: Apache-2.0
// Q2: isEqual(_:) of the NSSet a, b with nil.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_q2_isequal_nil(_ r: Recorder) {
    let s = sset(["a", "b"])
    let o: Any? = nil as Any?
    r.record("equal", s.isEqual(o))
}
