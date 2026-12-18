// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_divide_1_maxXEdge(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    func components(_ value: CGRect) -> [String] {
        bits([value.origin.x, value.origin.y, value.size.width, value.size.height])
    }
    let value: CGRect = CGRect(x: 10, y: 9, width: -8, height: -6)
    let distances: [CGFloat] = [0, 2.25, 6, 8, 20, -1, .nan]
    for (index, distance) in (distances).enumerated() {
        let result = value.divided(atDistance: distance, from: .maxXEdge)
        r.record("slice_\(index)", components(result.slice))
        r.record("remainder_\(index)", components(result.remainder))
    }
}
