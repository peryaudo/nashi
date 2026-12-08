// SPDX-License-Identifier: Apache-2.0
// M11: NSSet of numbers as? NSMutableSet: is nil.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSSet_m11_immutable_as_mutable_other(_ r: Recorder) {
    let s: AnyObject = nset([1, 2, 3])
    r.record("is_nil", (s as? NSMutableSet) == nil)
}
