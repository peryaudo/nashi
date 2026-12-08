// SPDX-License-Identifier: Apache-2.0
// M11: NSMutableSet().isKind(of: NSSet.self).
import Foundation
import ProbeKit

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_m11_mutable_kind_set(_ r: Recorder) {
    r.record("is_nsset", kind(NSMutableSet(), NSSet.self))
}
