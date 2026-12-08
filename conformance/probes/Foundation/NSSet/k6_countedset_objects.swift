// SPDX-License-Identifier: Apache-2.0
// K6: whether NSCountedSet(objects: "a", "a"), an initializer of a superclass, builds; class and count.
import Foundation
import ProbeKit

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_k6_countedset_objects(_ r: Recorder) {
    let s = NSCountedSet(objects: "a", "a")
    r.record("is_class", kind(s, NSCountedSet.self))
    r.record("count", s.count)
}
