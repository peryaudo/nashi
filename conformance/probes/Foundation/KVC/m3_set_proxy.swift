// SPDX-License-Identifier: Apache-2.0
// M3: mutableSetValue(forKey:) with a set property.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var tags: NSSet = ["a"]
}

func probe_Foundation_KVC_m3_set_proxy(_ r: Recorder) {
    let o = Holder()
    let p = o.mutableSetValue(forKey: "tags")
    r.record("count_before", p.count)
    p.add("b")
    r.record("count_after", p.count)
    r.record("tags", o.tags.allObjects.compactMap { $0 as? String }.sorted())
}
