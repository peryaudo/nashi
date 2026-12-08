// SPDX-License-Identifier: Apache-2.0
// K2: whether an NSCountedSet array literal with a repeat builds; its class, count and counter.
import Foundation
import ProbeKit

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_k2_literal_counted(_ r: Recorder) {
    let c: NSCountedSet = ["a", "a"]
    r.record("is_nscountedset", kind(c, NSCountedSet.self))
    r.record("count", c.count)
    r.record("count_for_a", c.count(for: "a"))
}
