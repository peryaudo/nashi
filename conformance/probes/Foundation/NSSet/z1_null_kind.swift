// SPDX-License-Identifier: Apache-2.0
// Z1: NSNull().isKind(of: NSNull.self) and NSNull() is NSObject.
import Foundation
import ProbeKit

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_z1_null_kind(_ r: Recorder) {
    let n = NSNull()
    r.record("is_nsnull", kind(n, NSNull.self))
    r.record("is_nsobject", (n as Any) is NSObject)
}
