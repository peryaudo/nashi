// SPDX-License-Identifier: Apache-2.0
// K5: NSMutableSet(set:) with an NSSet variable: whether it builds; count.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_k5_set_nsset_variable_nsmutableset(_ r: Recorder) {
    let v: NSSet = sset(["a", "b"])
    let s = NSMutableSet(set: v)
    r.record("is_class", kind(s, NSMutableSet.self))
    r.record("count", s.count)
}
