// SPDX-License-Identifier: Apache-2.0
// K4: NSMutableSet(objects: nil, count: 0): whether it builds; class and count.
import Foundation
import ProbeKit

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_k4_objects_count_nil_nsmutableset(_ r: Recorder) {
    let s = NSMutableSet(objects: nil, count: 0)
    r.record("is_class", kind(s, NSMutableSet.self))
    r.record("count", s.count)
}
