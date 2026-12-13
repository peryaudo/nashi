// SPDX-License-Identifier: Apache-2.0
// M0: removeLastObject on an empty array proxy backed by an ivar.
import Foundation
import ProbeKit


private final class H: NSObject {
    @objc var _items: NSArray = NSArray()
}

func probe_Foundation_KVC_m0_remove_last_ivar_empty(_ r: Recorder) {
    let o = H()
    let p = o.mutableArrayValue(forKey: "items")
    r.record("count_before", p.count)
    p.removeLastObject()
    r.record("count_after", p.count)
    r.record("ivar_count", o._items.count)
}
