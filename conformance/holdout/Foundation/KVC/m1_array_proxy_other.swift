// SPDX-License-Identifier: Apache-2.0
// M1: removing through the array proxy.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var items: [String] = ["a", "b", "c"]
}

func probe_Foundation_KVC_m1_array_proxy_other(_ r: Recorder) {
    let o = Holder()
    let p = o.mutableArrayValue(forKey: "items")
    p.removeObject(at: 0)
    r.record("items", o.items)
}
