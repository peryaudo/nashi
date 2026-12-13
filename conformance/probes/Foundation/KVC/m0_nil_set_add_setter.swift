// SPDX-License-Identifier: Apache-2.0
// M0: add through a set proxy whose readable relationship is nil, with a setter.
import Foundation
import ProbeKit


private final class H: NSObject {
    var log: [String] = []
    var store: NSSet? = nil
    @objc var tags: NSSet? {
        get { log.append("get"); return store }
        set { log.append("set"); store = newValue }
    }
}

func probe_Foundation_KVC_m0_nil_set_add_setter(_ r: Recorder) {
    let o = H()
    let p = o.mutableSetValue(forKey: "tags")
    p.add("x")
    r.record("log", o.log)
    r.record("store", o.store?.allObjects.compactMap { $0 as? String }.sorted())
}
