// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_divide_nan_width_maxXEdge(_ r: Recorder) {
    func components(_ value: CGRect) -> [String] {
        let values = [value.origin.x, value.origin.y, value.size.width, value.size.height]
        return values.map { String(Double($0).bitPattern, radix: 16) }
    }
    let value = CGRect(x: 2, y: 3, width: CGFloat.nan, height: 6)
    let distances: [CGFloat] = [-1, 2.25, .nan]
    for (index, distance) in distances.enumerated() {
        let result = value.divided(atDistance: distance, from: .maxXEdge)
        r.record("slice_\(index)", components(result.slice))
        r.record("remainder_\(index)", components(result.remainder))
    }
}
