// SPDX-License-Identifier: Apache-2.0
// M5: mutableArrayValue(forKeyPath:) resolves the path first.
import Foundation
import ProbeKit

private final class Inner: NSObject {
    @objc var items: [String] = []
}
private final class Outer: NSObject {
    @objc var inner = Inner()
}

func probe_Foundation_KVC_m5_key_path_proxy(_ r: Recorder) {
    let o = Outer()
    o.mutableArrayValue(forKeyPath: "inner.items").add("x")
    r.record("items", o.inner.items)
}
