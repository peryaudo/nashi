// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_offset_reversed_rounding(_ r: Recorder) {
    let value = CGRect(x: 0.1, y: 0.1, width: -0.7, height: -0.7)
    let result = value.offsetBy(dx: 0.3, dy: 0.3)
    r.record("components", [result.origin.x, result.origin.y, result.size.width, result.size.height].map {
        String(Double($0).bitPattern, radix: 16)
    })
}
