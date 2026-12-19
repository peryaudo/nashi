// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_chestnut_cottage_smoke(_ r: Recorder) {
    let v = CGRect.null.applying(CGAffineTransform(translationX: -12, y: 5))
    r.record("rectangle", [v.origin.x, v.origin.y, v.size.width, v.size.height].map { Double($0) })
    r.record("null", v.isNull)
    r.record("infinite", v.isInfinite)
    r.record("empty", v.isEmpty)
}
