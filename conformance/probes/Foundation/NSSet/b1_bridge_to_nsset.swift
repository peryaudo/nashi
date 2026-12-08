// SPDX-License-Identifier: Apache-2.0
// B1: a Set<String> bridged with as NSSet: count, member class, contains, mutability.
import Foundation
import ProbeKit

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_b1_bridge_to_nsset(_ r: Recorder) {
    let v: Set<String> = ["a", "b"]
    let s = v as NSSet
    r.record("count", s.count)
    r.record("any_is_nsstring", s.anyObject() is NSString)
    r.record("contains_a", s.contains("a"))
    r.record("is_nsmutableset", kind(s, NSMutableSet.self))
}
