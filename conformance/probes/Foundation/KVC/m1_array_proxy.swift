// SPDX-License-Identifier: Apache-2.0
// M1: mutableArrayValue(forKey:) with only a property.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var items: [String] = ["a"]
}

func probe_Foundation_KVC_m1_array_proxy(_ r: Recorder) {
    let o = Holder()
    let p = o.mutableArrayValue(forKey: "items")
    r.record("count_before", p.count)
    p.add("x")
    r.record("count_after", p.count)
    r.record("items", o.items)
}
