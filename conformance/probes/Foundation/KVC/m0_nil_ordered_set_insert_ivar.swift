// SPDX-License-Identifier: Apache-2.0
// M0: insert at index zero through an ordered-set proxy backed by a nil ivar.
import Foundation
import ProbeKit


private final class H: NSObject {
    @objc var _tags: NSOrderedSet? = nil
}

func probe_Foundation_KVC_m0_nil_ordered_set_insert_ivar(_ r: Recorder) {
    let o = H()
    let p = o.mutableOrderedSetValue(forKey: "tags")
    p.insert("x", at: 0)
    r.record("ivar", o._tags?.array.compactMap { $0 as? String })
}
