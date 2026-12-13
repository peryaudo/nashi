// SPDX-License-Identifier: Apache-2.0
// M3: add through an ordered-set proxy, read back only the property (the proxy is not read).
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var tags: NSOrderedSet = NSOrderedSet(array: ["a"])
}

func probe_Foundation_KVC_m3_ordered_set_proxy_add_only(_ r: Recorder) {
    let o = Holder()
    let p = o.mutableOrderedSetValue(forKey: "tags")
    p.add("b")
    r.record("tags", o.tags.array.compactMap { $0 as? String })
}
