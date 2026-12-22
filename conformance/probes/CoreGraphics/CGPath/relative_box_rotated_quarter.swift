// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_relative_box_rotated_quarter(_ r: Recorder) {
    let p = CGMutablePath()
    p.addRelativeArc(center: .zero, radius: 100, startAngle: 0, delta: .pi / 2, transform: CGAffineTransform(rotationAngle: .pi / 6))
    for (key, box) in [("controlBox", p.boundingBox), ("pathBox", p.boundingBoxOfPath)] {
        r.record(key, [box.origin.x, box.origin.y, box.size.width, box.size.height].map { Double($0) })
    }
}
