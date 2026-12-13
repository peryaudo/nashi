// SPDX-License-Identifier: Apache-2.0
// M3: remove(_:) through a property-backed set proxy.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var tags: NSSet = ["u", "v", "w"]
}

func probe_Foundation_KVC_m3_set_proxy_remove(_ r: Recorder) {
    let o = Holder()
    let p = o.mutableSetValue(forKey: "tags")
    p.remove("v")
    r.record("count_after", p.count)
    r.record("tags", o.tags.allObjects.compactMap { $0 as? String }.sorted())
}
