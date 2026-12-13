// SPDX-License-Identifier: Apache-2.0
// M0: insert at index zero through an array proxy backed by a nil ivar.
import Foundation
import ProbeKit


private final class H: NSObject {
    @objc var _items: NSArray? = nil
}

func probe_Foundation_KVC_m0_nil_array_insert_ivar(_ r: Recorder) {
    let o = H()
    let p = o.mutableArrayValue(forKey: "items")
    p.insert("x", at: 0)
    r.record("ivar", o._items?.compactMap { $0 as? String })
}
