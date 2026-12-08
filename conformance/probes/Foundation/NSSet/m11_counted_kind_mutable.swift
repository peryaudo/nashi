// SPDX-License-Identifier: Apache-2.0
// M11: NSCountedSet(capacity: 0).isKind(of: NSMutableSet.self).
import Foundation
import ProbeKit

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_m11_counted_kind_mutable(_ r: Recorder) {
    r.record("is_nsmutableset", kind(NSCountedSet(capacity: 0), NSMutableSet.self))
}
