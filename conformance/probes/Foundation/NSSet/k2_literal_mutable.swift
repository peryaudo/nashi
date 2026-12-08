// SPDX-License-Identifier: Apache-2.0
// K2: whether an NSMutableSet array literal builds; its class and count.
import Foundation
import ProbeKit

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_k2_literal_mutable(_ r: Recorder) {
    let m: NSMutableSet = ["a"]
    r.record("is_nsmutableset", kind(m, NSMutableSet.self))
    r.record("count", m.count)
}
