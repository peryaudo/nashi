// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_apricot_summit_lichen(_ r: Recorder) {
    let v = CGRect(x: 2, y: -3, width: -8, height: 3).applying(CGAffineTransform(translationX: -3, y: 7))
    r.record("rectangle", [v.origin.x, v.origin.y, v.size.width, v.size.height].map { Double($0) })
    r.record("null", v.isNull)
    r.record("infinite", v.isInfinite)
    r.record("empty", v.isEmpty)
}
