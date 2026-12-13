// SPDX-License-Identifier: Apache-2.0
// M6: `index(of:)` for a present and an absent member on a setter-backed ordered-set proxy.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var tags: NSOrderedSet = NSOrderedSet(array: ["a", "b", "c"])
}

func probe_Foundation_KVC_m6_ordered_set_proxy_index_of_property(_ r: Recorder) {
    let o = Holder()
    let p = o.mutableOrderedSetValue(forKey: "tags")
    let present = p.index(of: "c")
    r.record("present", present == NSNotFound ? -1 : present)
    let absent = p.index(of: "zz")
    r.record("absent", absent == NSNotFound ? -1 : absent)
}
