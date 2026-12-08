// SPDX-License-Identifier: Apache-2.0
// Q6: mutableCopy() of an NSSet of numbers: identity, class, original's count after the copy changes.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_q6_mutablecopy_immutable_other(_ r: Recorder) {
    let s = nset([1, 2])
    let c = s.mutableCopy()
    r.record("identical", (c as AnyObject) === s)
    r.record("is_nsmutableset", kind(c, NSMutableSet.self))
    (c as? NSMutableSet)?.add(num(3))
    r.record("original_count", s.count)
    r.record("copy_count", (c as? NSSet)?.count ?? -1)
}
