// SPDX-License-Identifier: Apache-2.0
// Q10: a Swift Set<NSSet> of two equal NSSets that are not one object: its count.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_q10_swift_set_of_nssets(_ r: Recorder) {
    let a = sset(["a", "b"])
    let b = sset(["b", "a"])
    let s: Set<NSSet> = [a, b]
    r.record("distinct_objects", a !== b)
    r.record("count", s.count)
}
