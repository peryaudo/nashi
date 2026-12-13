// SPDX-License-Identifier: Apache-2.0
// M5: mutableSetValue(forKeyPath:) on an empty set at inner.tags.
import Foundation
import ProbeKit

private final class Inner: NSObject {
    @objc var tags = NSSet()
}
private final class Outer: NSObject {
    @objc var inner = Inner()
}

func probe_Foundation_KVC_m5_key_path_set_proxy(_ r: Recorder) {
    let o = Outer()
    o.mutableSetValue(forKeyPath: "inner.tags").add("x")
    r.record("tags", o.inner.tags.allObjects.compactMap { $0 as? String })
}
