// SPDX-License-Identifier: Apache-2.0
// AnyHashable of NSIndexPath.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_bridge_any_hashable(_ r: Recorder) {
    let ns = NSIndexPath(index: 1)
    let ip = IndexPath(index: 1)
    r.record("equal", AnyHashable(ns) == AnyHashable(ip))
    r.record("baseIsIndexPath", AnyHashable(ns).base is IndexPath)
    r.record("setCount", Set<AnyHashable>([AnyHashable(ns), AnyHashable(ip)]).count)
}
