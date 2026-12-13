// SPDX-License-Identifier: Apache-2.0
// M0: insert through an ordered-set proxy whose readable relationship is nil, with a setter.
import Foundation
import ProbeKit


private final class H: NSObject {
    var log: [String] = []
    var store: NSOrderedSet? = nil
    @objc var tags: NSOrderedSet? {
        get { log.append("get"); return store }
        set { log.append("set"); store = newValue }
    }
}

func probe_Foundation_KVC_m0_nil_orderedset_insert_setter(_ r: Recorder) {
    let o = H()
    let p = o.mutableOrderedSetValue(forKey: "tags")
    p.insert("x", at: 0)
    r.record("log", o.log)
    r.record("store", o.store?.array.compactMap { $0 as? String })
}
