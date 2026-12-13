// SPDX-License-Identifier: Apache-2.0
// M1: removeObject(at:) at a middle index through a property-backed array proxy.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var items: [String] = ["p", "q", "r", "s"]
}

func probe_Foundation_KVC_m1_array_proxy_remove_at(_ r: Recorder) {
    let o = Holder()
    let p = o.mutableArrayValue(forKey: "items")
    p.removeObject(at: 2)
    r.record("count_after", p.count)
    r.record("items", o.items)
}
