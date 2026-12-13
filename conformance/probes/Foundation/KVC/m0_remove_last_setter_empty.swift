// SPDX-License-Identifier: Apache-2.0
// M0: removeLastObject on an empty array proxy backed by a setter.
import Foundation
import ProbeKit


private final class H: NSObject {
    var log: [String] = []
    var store: NSArray = NSArray()
    @objc var items: NSArray {
        get { log.append("get"); return store }
        set { log.append("set"); store = newValue }
    }
}

func probe_Foundation_KVC_m0_remove_last_setter_empty(_ r: Recorder) {
    let o = H()
    let p = o.mutableArrayValue(forKey: "items")
    r.record("count_before", p.count)
    p.removeLastObject()
    r.record("count_after", p.count)
    r.record("store_count", o.store.count)
    r.record("setter_called", o.log.contains("set"))
}
