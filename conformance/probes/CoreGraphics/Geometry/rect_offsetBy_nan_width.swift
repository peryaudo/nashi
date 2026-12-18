// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_offsetBy_nan_width(_ r: Recorder) {
    let value = CGRect(x: 2, y: 3, width: CGFloat.nan, height: 6)
    let result = value.offsetBy(dx: 2, dy: -3)
    let components = [result.origin.x, result.origin.y, result.size.width, result.size.height]
    r.record("result", components.map { String(Double($0).bitPattern, radix: 16) })
}
