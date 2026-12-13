// SPDX-License-Identifier: Apache-2.0
// M3: add through a set proxy, read back only the property (the proxy is not read).
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var tags: NSSet = ["a"]
}

func probe_Foundation_KVC_m3_set_proxy_add_only(_ r: Recorder) {
    let o = Holder()
    let p = o.mutableSetValue(forKey: "tags")
    p.add("b")
    r.record("tags", o.tags.allObjects.compactMap { $0 as? String }.sorted())
}
