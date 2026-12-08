// SPDX-License-Identifier: Apache-2.0
// L6: anyObject() on the numbers 1 to 8: whether two calls answer the same object.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_l6_any_twice_same(_ r: Recorder) {
    let s = nset([1, 2, 3, 4, 5, 6, 7, 8])
    r.record("same", same(s.anyObject(), s.anyObject()))
}
