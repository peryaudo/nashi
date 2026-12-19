// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_derived_reversed_rounding(_ r: Recorder) {
    let value = CGRect(x: 0.1, y: 0.1, width: -0.7, height: -0.7)
    r.record("coordinates", [value.minX, value.midX, value.maxX, value.minY, value.midY, value.maxY].map {
        String(Double($0).bitPattern, radix: 16)
    })
    let standardized = value.standardized
    r.record("standardized", [standardized.origin.x, standardized.origin.y, standardized.size.width, standardized.size.height].map {
        String(Double($0).bitPattern, radix: 16)
    })
}
