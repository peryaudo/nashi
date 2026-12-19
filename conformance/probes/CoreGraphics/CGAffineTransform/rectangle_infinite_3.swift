// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_rectangle_infinite_3(_ r: Recorder) {
    let v = CGRect.infinite.applying(CGAffineTransform(rotationAngle: .pi/4))
    r.record("rectangle", [v.origin.x, v.origin.y, v.size.width, v.size.height].map { Double($0) })
    r.record("null", v.isNull)
    r.record("infinite", v.isInfinite)
    r.record("empty", v.isEmpty)
}
