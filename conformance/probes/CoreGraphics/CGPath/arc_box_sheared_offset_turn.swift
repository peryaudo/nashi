// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_arc_box_sheared_offset_turn(_ r: Recorder) {
    let p = CGMutablePath()
    let shear = CGAffineTransform(a: 1, b: 0, c: 0.5, d: 1, tx: 0, ty: 0)
    p.addArc(center: .zero, radius: 100, startAngle: .pi / 3, endAngle: .pi / 3 + 2 * .pi, clockwise: false, transform: shear)
    for (key, box) in [("controlBox", p.boundingBox), ("pathBox", p.boundingBoxOfPath)] {
        r.record(key, [box.origin.x, box.origin.y, box.size.width, box.size.height].map { Double($0) })
    }
}
