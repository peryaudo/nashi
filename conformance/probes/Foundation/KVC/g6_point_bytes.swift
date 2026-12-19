// SPDX-License-Identifier: Apache-2.0
// G8: the encoding and contents of a CGPoint boxed by a KVC getter.
import Foundation
import ProbeKit

private final class PointHolder: NSObject {
    @objc var point: CGPoint = CGPoint(x: -2.5, y: 7.25)
}

func probe_Foundation_KVC_g6_point_bytes(_ r: Recorder) {
    let o = PointHolder()
    let result = o.value(forKey: "point")
    r.record("is_value", result is NSValue)
    guard let value = result as? NSValue else { return }
    r.record("objc_type", String(cString: value.objCType))
    var point = CGPoint.zero
    value.getValue(&point, size: MemoryLayout<CGPoint>.size)
    r.record("x", Double(point.x))
    r.record("y", Double(point.y))
}
