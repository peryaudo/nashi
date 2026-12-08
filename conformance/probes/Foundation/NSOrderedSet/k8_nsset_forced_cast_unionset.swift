// SPDX-License-Identifier: Apache-2.0
// K: whether an NSSet passes to unionSet(_:) through `as! Set<AnyHashable>`.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k8_nsset_forced_cast_unionset(_ r: Recorder) {
    let f: () -> Void = {
        let m = NSMutableOrderedSet()
        let n = NSSet()
        m.unionSet(n as! Set<AnyHashable>)
    }
    _ = f
    r.record("compiled", true)
}
