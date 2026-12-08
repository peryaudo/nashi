// SPDX-License-Identifier: Apache-2.0
// K5: NSSet(set:) with a Set<String> variable: whether it builds; count.
import Foundation
import ProbeKit

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_k5_set_swift_variable_nsset(_ r: Recorder) {
    let v: Set<String> = ["a", "b", "c"]
    let s = NSSet(set: v)
    r.record("is_class", kind(s, NSSet.self))
    r.record("count", s.count)
}
