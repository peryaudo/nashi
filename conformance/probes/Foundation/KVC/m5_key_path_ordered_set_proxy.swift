// SPDX-License-Identifier: Apache-2.0
// M5: mutableOrderedSetValue(forKeyPath:) on an empty ordered set at inner.tags.
import Foundation
import ProbeKit

private final class Inner: NSObject {
    @objc var tags = NSOrderedSet()
}
private final class Outer: NSObject {
    @objc var inner = Inner()
}

func probe_Foundation_KVC_m5_key_path_ordered_set_proxy(_ r: Recorder) {
    let o = Outer()
    o.mutableOrderedSetValue(forKeyPath: "inner.tags").add("x")
    r.record("tags", o.inner.tags.array.compactMap { $0 as? String })
}
