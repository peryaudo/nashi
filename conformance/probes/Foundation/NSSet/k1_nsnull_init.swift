// SPDX-License-Identifier: Apache-2.0
// K1: whether NSNull() builds and the object is an NSNull at run time.
import Foundation
import ProbeKit

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_k1_nsnull_init(_ r: Recorder) {
    let n: NSNull = NSNull()
    r.record("is_nsnull", kind(n, NSNull.self))
}
