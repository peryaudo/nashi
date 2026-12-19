// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_acacia_desert_sunset(_ r: Recorder) {
    let v = CGRect(x: -5, y: 10, width: 0, height: 5).applying(CGAffineTransform(translationX: -3, y: 7))
    r.record("rectangle", [v.origin.x, v.origin.y, v.size.width, v.size.height].map { Double($0) })
    r.record("null", v.isNull)
    r.record("infinite", v.isInfinite)
    r.record("empty", v.isEmpty)
}
