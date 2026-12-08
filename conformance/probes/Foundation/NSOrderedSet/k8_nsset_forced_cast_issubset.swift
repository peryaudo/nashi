// SPDX-License-Identifier: Apache-2.0
// K: whether an NSSet passes to isSubset(of:) through `as! Set<AnyHashable>`.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k8_nsset_forced_cast_issubset(_ r: Recorder) {
    let f: () -> Void = {
        let s = NSOrderedSet()
        let n = NSSet()
        _ = s.isSubset(of: n as! Set<AnyHashable>)
    }
    _ = f
    r.record("compiled", true)
}
