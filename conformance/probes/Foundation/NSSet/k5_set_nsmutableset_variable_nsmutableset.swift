// SPDX-License-Identifier: Apache-2.0
// K5: NSMutableSet(set:) with an NSMutableSet variable: whether it builds; count.
import Foundation
import ProbeKit

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_k5_set_nsmutableset_variable_nsmutableset(_ r: Recorder) {
    let v: NSMutableSet = mset(["a", "b"])
    let s = NSMutableSet(set: v)
    r.record("is_class", kind(s, NSMutableSet.self))
    r.record("count", s.count)
}
