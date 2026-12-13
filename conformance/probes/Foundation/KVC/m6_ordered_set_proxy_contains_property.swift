// SPDX-License-Identifier: Apache-2.0
// M6: `contains` for a present and an absent member on a setter-backed ordered-set proxy.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var tags: NSOrderedSet = NSOrderedSet(array: ["a", "b", "c"])
}

func probe_Foundation_KVC_m6_ordered_set_proxy_contains_property(_ r: Recorder) {
    let o = Holder()
    let p = o.mutableOrderedSetValue(forKey: "tags")
    r.record("present", p.contains("c"))
    r.record("absent", p.contains("zz"))
}
