// SPDX-License-Identifier: Apache-2.0
// Y1: copy() calls copy(with:) once with a nil zone.
import Foundation
import ProbeKit

private final class Copier: NSObject, NSCopying {
    var n: Int
    var calls = 0
    var zoneWasNil = false
    init(_ n: Int) { self.n = n }
    func copy(with zone: NSZone? = nil) -> Any {
        calls += 1
        zoneWasNil = zone == nil
        return Copier(n)
    }
}

func probe_Foundation_NSObject_y1_copy_calls_copy_with(_ r: Recorder) {
    let c = Copier(7)
    let d = c.copy()
    r.record("distinct", d as AnyObject !== c)
    r.record("is_copier", d is Copier)
    r.record("n", (d as? Copier)?.n)
    r.record("calls", c.calls)
    r.record("zone_nil", c.zoneWasNil)
}
