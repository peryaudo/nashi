// SPDX-License-Identifier: Apache-2.0
// M11: NSSet(array:).isKind(of: NSMutableSet.self).
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_m11_immutable_kind_mutable(_ r: Recorder) {
    r.record("is_nsmutableset", kind(sset(["a"]), NSMutableSet.self))
}
