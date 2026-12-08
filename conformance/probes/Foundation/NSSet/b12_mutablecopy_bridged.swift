// SPDX-License-Identifier: Apache-2.0
// B12: mutableCopy() of a set bridged from a Swift set: class and count after a member is added.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_b12_mutablecopy_bridged(_ r: Recorder) {
    let v: Set<String> = ["a", "b"]
    let s = v as NSSet
    let c = s.mutableCopy()
    r.record("is_nsmutableset", kind(c, NSMutableSet.self))
    (c as? NSMutableSet)?.add(str("c"))
    r.record("count", (c as? NSSet)?.count ?? -1)
    r.record("source_count", s.count)
}
