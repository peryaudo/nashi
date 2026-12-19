// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_rectangle_nan_source(_ r: Recorder) {
    let v = CGRect(x: CGFloat.nan, y: 3, width: 4, height: 5).applying(CGAffineTransform(translationX: -3, y: 7))
    r.record("rectangle", [v.origin.x, v.origin.y, v.size.width, v.size.height].map { Double($0) })
    r.record("null", v.isNull)
    r.record("infinite", v.isInfinite)
    r.record("empty", v.isEmpty)
}
