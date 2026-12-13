// SPDX-License-Identifier: Apache-2.0
// M0: add through an array proxy whose readable relationship is nil, with a setter.
import Foundation
import ProbeKit


private final class H: NSObject {
    var log: [String] = []
    var store: NSArray? = nil
    @objc var items: NSArray? {
        get { log.append("get"); return store }
        set { log.append("set"); store = newValue }
    }
}

func probe_Foundation_KVC_m0_nil_array_add_setter(_ r: Recorder) {
    let o = H()
    let p = o.mutableArrayValue(forKey: "items")
    p.add("x")
    r.record("log", o.log)
    r.record("store", o.store?.compactMap { $0 as? String })
}
