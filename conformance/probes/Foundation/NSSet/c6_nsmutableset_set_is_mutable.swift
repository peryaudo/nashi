// SPDX-License-Identifier: Apache-2.0
// C6: whether NSMutableSet(set:) is an NSMutableSet.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_c6_nsmutableset_set_is_mutable(_ r: Recorder) {
    let s = NSMutableSet(set: sset(["a"]))
    r.record("is_nsmutableset", kind(s, NSMutableSet.self))
}
