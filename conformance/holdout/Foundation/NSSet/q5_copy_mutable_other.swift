// SPDX-License-Identifier: Apache-2.0
// Q5: copy() of an NSMutableSet of numbers: identity, class, count after the original is emptied.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_q5_copy_mutable_other(_ r: Recorder) {
    let m = NSMutableSet()
    for i in [1, 2, 3] { m.add(num(i)) }
    let c = m.copy()
    r.record("identical", (c as AnyObject) === m)
    r.record("is_nsmutableset", kind(c, NSMutableSet.self))
    m.removeAllObjects()
    r.record("count_after", (c as? NSSet)?.count ?? -1)
}
