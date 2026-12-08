// SPDX-License-Identifier: Apache-2.0
// Q5: copy() of an NSSet made with init(array:): whether it is the original.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_q5_copy_immutable_identity(_ r: Recorder) {
    let s = sset(["a", "b"])
    let c = s.copy() as AnyObject
    r.record("identical", c === s)
}
