// SPDX-License-Identifier: Apache-2.0
// AnyHashable with other paths.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_bridge_any_hashable_other(_ r: Recorder) {
    let ns = NSIndexPath(indexes: [3, 4], length: 2)
    let ip: IndexPath = [3, 4]
    r.record("equal", AnyHashable(ns) == AnyHashable(ip))
    r.record("different", AnyHashable(ns) == AnyHashable(IndexPath(index: 3)))
    r.record("setCount", Set<AnyHashable>([AnyHashable(ns), AnyHashable(ip)]).count)
}
