// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_integral_fractional_empty(_ r: Recorder) {
    let value = CGRect(x: -1.25, y: 2.75, width: 0, height: 0)
    let result = value.integral
    r.record("components", [result.origin.x, result.origin.y, result.size.width, result.size.height].map {
        String(Double($0).bitPattern, radix: 16)
    })
}
