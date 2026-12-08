// SPDX-License-Identifier: Apache-2.0
// K5: NSCountedSet(set:) with a Swift set literal: whether it builds; count.
import Foundation
import ProbeKit

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_k5_set_literal_nscountedset(_ r: Recorder) {
    let s = NSCountedSet(set: ["a", "b"])
    r.record("is_class", kind(s, NSCountedSet.self))
    r.record("count", s.count)
}
