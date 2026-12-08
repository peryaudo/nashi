// SPDX-License-Identifier: Apache-2.0
// L6: anyObject() on the numbers 1 to 8: whether it is a member.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSSet_l6_any_is_member(_ r: Recorder) {
    let s = nset([1, 2, 3, 4, 5, 6, 7, 8])
    let a = s.anyObject()
    r.record("is_member", a.map { s.contains($0) } ?? false)
}
