// SPDX-License-Identifier: Apache-2.0
// K4: NSSet(objects: nil, count: 0): whether it builds; class and count.
import Foundation
import ProbeKit

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_k4_objects_count_nil_nsset(_ r: Recorder) {
    let s = NSSet(objects: nil, count: 0)
    r.record("is_class", kind(s, NSSet.self))
    r.record("count", s.count)
}
