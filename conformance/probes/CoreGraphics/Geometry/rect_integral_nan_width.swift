// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_integral_nan_width(_ r: Recorder) {
    let value = CGRect(x: 2.25, y: 3.5, width: CGFloat.nan, height: 6.25)
    let result = value.integral
    let components = [result.origin.x, result.origin.y, result.size.width, result.size.height]
    r.record("integral", components.map { String(Double($0).bitPattern, radix: 16) })
}
