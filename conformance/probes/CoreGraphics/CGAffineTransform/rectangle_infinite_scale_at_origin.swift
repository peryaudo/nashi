// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_rectangle_infinite_scale_at_origin(_ r: Recorder) {
    let rect = CGRect(x: 0, y: 0, width: 4, height: 10)
    let v = rect.applying(CGAffineTransform(scaleX: .infinity, y: 2))
    r.record("rectangle", [v.origin.x, v.origin.y, v.size.width, v.size.height].map { Double($0) })
    r.record("null", v.isNull)
    r.record("infinite", v.isInfinite)
    r.record("empty", v.isEmpty)
}
