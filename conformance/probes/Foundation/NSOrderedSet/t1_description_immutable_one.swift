// SPDX-License-Identifier: Apache-2.0
// T1: description of an NSOrderedSet (one).
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_t1_description_immutable_one(_ r: Recorder) {
    let s = oset(["a"])
    let d = s.description
    r.record("text", d)
    r.record("utf16", d.utf16.map { Int($0) })
}
