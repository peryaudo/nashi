// SPDX-License-Identifier: Apache-2.0
// M3: mutableOrderedSetValue(forKey:) with an ordered-set property.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var tags: NSOrderedSet = NSOrderedSet(array: ["a"])
}

func probe_Foundation_KVC_m3_ordered_set_proxy(_ r: Recorder) {
    let o = Holder()
    let p = o.mutableOrderedSetValue(forKey: "tags")
    r.record("count_before", p.count)
    p.add("b")
    r.record("count_after", p.count)
    r.record("tags", o.tags.array.compactMap { $0 as? String })
}
