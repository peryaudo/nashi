// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_union_reversed_rounding(_ r: Recorder) {
    let value = CGRect(x: 0.1, y: 0.1, width: -0.7, height: -0.7)
    let other = CGRect(x: -0.901, y: -0.901, width: 0.5, height: 0.5)
    let result = value.union(other)
    r.record("result", [result.origin.x, result.origin.y, result.size.width, result.size.height].map {
        String(Double($0).bitPattern, radix: 16)
    })
}
