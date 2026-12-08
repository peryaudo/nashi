// SPDX-License-Identifier: Apache-2.0
// Q2: isEqual(_:) and == of an NSSet with itself.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_q2_isequal_self(_ r: Recorder) {
    let s = sset(["a", "b"])
    r.record("isequal", s.isEqual(s))
    r.record("eq", s == s)
}
