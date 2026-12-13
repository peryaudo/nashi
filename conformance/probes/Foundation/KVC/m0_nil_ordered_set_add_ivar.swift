// SPDX-License-Identifier: Apache-2.0
// M0: add through an ordered-set proxy backed by a nil ivar.
import Foundation
import ProbeKit


private final class H: NSObject {
    @objc var _tags: NSOrderedSet? = nil
}

func probe_Foundation_KVC_m0_nil_ordered_set_add_ivar(_ r: Recorder) {
    let o = H()
    let p = o.mutableOrderedSetValue(forKey: "tags")
    p.add("x")
    r.record("ivar", o._tags?.array.compactMap { $0 as? String })
}
