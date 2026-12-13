// SPDX-License-Identifier: Apache-2.0
// M0: removeLastObject on a nonempty array proxy backed by a setter (one step short of the empty case).
import Foundation
import ProbeKit


private final class H: NSObject {
    var log: [String] = []
    var store: NSArray = ["a", "b"]
    @objc var items: NSArray {
        get { store }
        set { log.append("set"); store = newValue }
    }
}

func probe_Foundation_KVC_m0_remove_last_setter_nonempty(_ r: Recorder) {
    let o = H()
    let p = o.mutableArrayValue(forKey: "items")
    p.removeLastObject()
    r.record("store", o.store.compactMap { $0 as? String })
    r.record("log", o.log)
}
