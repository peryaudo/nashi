// SPDX-License-Identifier: Apache-2.0
// T1: description of an NSOrderedSet holding x, y, z.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_t1_description_immutable_two_other(_ r: Recorder) {
    let s = oset(["x", "y", "z"])
    let d = s.description
    r.record("text", d)
    r.record("utf16", d.utf16.map { Int($0) })
}
