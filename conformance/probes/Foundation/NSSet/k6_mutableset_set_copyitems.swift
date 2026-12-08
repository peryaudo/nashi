// SPDX-License-Identifier: Apache-2.0
// K6: whether NSMutableSet(set:copyItems:), an initializer of a superclass, builds; class and count.
import Foundation
import ProbeKit

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_k6_mutableset_set_copyitems(_ r: Recorder) {
    let s = NSMutableSet(set: ["a", "b"], copyItems: false)
    r.record("is_class", kind(s, NSMutableSet.self))
    r.record("count", s.count)
}
