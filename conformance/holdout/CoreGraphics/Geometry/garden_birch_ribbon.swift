// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_birch_ribbon(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 17.0) }
    }
    func components(_ value: CGRect) -> [String] {
        bits([value.origin.x, value.origin.y, value.size.width, value.size.height])
    }
    let value: CGRect = CGRect(x: 11.0, y: 8.0, width: -8, height: -6)
    let distances: [CGFloat] = [0, 2.25, 6, 8, 20, -1, .nan]
    for (index, distance) in (distances).enumerated() {
        let result = value.divided(atDistance: distance, from: .maxYEdge)
        r.record("slice_\(index)", components(result.slice))
        r.record("remainder_\(index)", components(result.remainder))
    }
}
