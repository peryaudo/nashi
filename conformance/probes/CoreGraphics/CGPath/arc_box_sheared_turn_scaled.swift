// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_arc_box_sheared_turn_scaled(_ r: Recorder) {
    let p = CGMutablePath()
    let center = CGPoint(x: 30, y: -20)
    let shear = CGAffineTransform(a: 1, b: 0, c: 0.5, d: 1, tx: 0, ty: 0)
    p.addArc(center: center, radius: 100, startAngle: 0, endAngle: 2 * .pi, clockwise: false, transform: shear)
    var scale = CGAffineTransform(scaleX: 2, y: 3)
    let result = p.mutableCopy(using: &scale)!
    for (key, box) in [("controlBox", result.boundingBox), ("pathBox", result.boundingBoxOfPath)] {
        r.record(key, [box.origin.x, box.origin.y, box.size.width, box.size.height].map { (Double($0) * 1e6).rounded() / 1e6 })
    }
}
