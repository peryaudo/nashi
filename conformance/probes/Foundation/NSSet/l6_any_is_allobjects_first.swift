// SPDX-License-Identifier: Apache-2.0
// L6: anyObject() on the numbers 1 to 8: whether it is allObjects[0].
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_l6_any_is_allobjects_first(_ r: Recorder) {
    let s = nset([1, 2, 3, 4, 5, 6, 7, 8])
    let all = s.allObjects
    r.record("same", same(s.anyObject(), all.first))
}
