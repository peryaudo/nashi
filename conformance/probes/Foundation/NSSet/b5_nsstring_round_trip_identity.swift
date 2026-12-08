// SPDX-License-Identifier: Apache-2.0
// B5: an immutable NSSet cast to Set<NSString> and back to NSSet: whether the result is the first.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_b5_nsstring_round_trip_identity(_ r: Recorder) {
    let s = sset(["a", "b"])
    let x = s as! Set<NSString>
    let back = x as NSSet
    r.record("identical", back === s)
}
