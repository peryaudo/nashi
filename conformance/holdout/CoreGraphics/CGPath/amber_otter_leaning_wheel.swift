// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_amber_otter_leaning_wheel(_ r: Recorder) {
    let p = CGMutablePath()
    let shear = CGAffineTransform(a: 1, b: 0, c: 0.75, d: 1, tx: 0, ty: 0)
    p.addRelativeArc(center: .zero, radius: 40, startAngle: .pi / 5, delta: 7 * .pi / 4, transform: shear)
    for (key, box) in [("controlBox", p.boundingBox), ("pathBox", p.boundingBoxOfPath)] {
        r.record(key, [box.origin.x, box.origin.y, box.size.width, box.size.height].map { Double($0) })
    }
}
