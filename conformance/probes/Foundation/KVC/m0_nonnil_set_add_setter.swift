// SPDX-License-Identifier: Apache-2.0
// M0: add through a set proxy over a nonempty relationship with a setter (one step short of nil).
import Foundation
import ProbeKit


private final class H: NSObject {
    var log: [String] = []
    var store: NSSet? = ["a"]
    @objc var tags: NSSet? {
        get { store }
        set { log.append("set"); store = newValue }
    }
}

func probe_Foundation_KVC_m0_nonnil_set_add_setter(_ r: Recorder) {
    let o = H()
    let p = o.mutableSetValue(forKey: "tags")
    p.add("x")
    r.record("log", o.log)
    r.record("store", o.store?.allObjects.compactMap { $0 as? String }.sorted())
}
