// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_prairie_marigold_parasol(_ r: Recorder) {
    func components(_ value: CGRect) -> [String] {
        let values = [value.origin.x, value.origin.y, value.size.width, value.size.height]
        return values.map { String(Double($0).bitPattern, radix: 16) }
    }
    let value = CGRect(x: -3, y: 4, width: CGFloat.nan, height: 10)
    let distances: [CGFloat] = [-2, 3.5, .nan]
    for (index, distance) in distances.enumerated() {
        let result = value.divided(atDistance: distance, from: .maxXEdge)
        r.record("slice_\(index)", components(result.slice))
        r.record("remainder_\(index)", components(result.remainder))
    }
}
