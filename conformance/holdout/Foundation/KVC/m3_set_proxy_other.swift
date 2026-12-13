// SPDX-License-Identifier: Apache-2.0
// M3: removing through the set proxy.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var tags: NSSet = ["a", "b"]
}

func probe_Foundation_KVC_m3_set_proxy_other(_ r: Recorder) {
    let o = Holder()
    o.mutableSetValue(forKey: "tags").remove("a")
    r.record("tags", o.tags.allObjects.compactMap { $0 as? String }.sorted())
}
