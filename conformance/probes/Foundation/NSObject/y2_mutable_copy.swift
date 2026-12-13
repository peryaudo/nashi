// SPDX-License-Identifier: Apache-2.0
// Y2: mutableCopy() calls mutableCopy(with:) once with a nil zone.
import Foundation
import ProbeKit

private final class MCopier: NSObject, NSMutableCopying {
    var n: Int
    var calls = 0
    var zoneWasNil = false
    init(_ n: Int) { self.n = n }
    func mutableCopy(with zone: NSZone? = nil) -> Any {
        calls += 1
        zoneWasNil = zone == nil
        return MCopier(n)
    }
}

func probe_Foundation_NSObject_y2_mutable_copy(_ r: Recorder) {
    let c = MCopier(9)
    let d = c.mutableCopy()
    r.record("distinct", d as AnyObject !== c)
    r.record("is_mcopier", d is MCopier)
    r.record("n", (d as? MCopier)?.n)
    r.record("calls", c.calls)
    r.record("zone_nil", c.zoneWasNil)
}
