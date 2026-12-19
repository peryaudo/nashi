// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_rectangle_single_nan_corner(_ r: Recorder) {
    let rect = CGRect(x: 0, y: 0, width: CGFloat.infinity, height: CGFloat.infinity)
    let t = CGAffineTransform(1, 1, -1, 1, 0, 0)
    let v = rect.applying(t)
    r.record("rectangle", [v.origin.x, v.origin.y, v.size.width, v.size.height].map { Double($0) })
    r.record("null", v.isNull)
    r.record("infinite", v.isInfinite)
    r.record("empty", v.isEmpty)
}
