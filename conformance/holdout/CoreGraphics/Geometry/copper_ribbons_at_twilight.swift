// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_copper_ribbons_at_twilight(_ r: Recorder) {
    func components(_ value: CGRect) -> [String] {
        [value.origin.x, value.origin.y, value.size.width, value.size.height].map {
            String(Double($0).bitPattern, radix: 16)
        }
    }
    let value = CGRect(x: 0.2, y: 0.2, width: 0.7, height: 0.7)
    let edges: [CGRectEdge] = [.minXEdge, .minYEdge, .maxXEdge, .maxYEdge]
    for (index, edge) in edges.enumerated() {
        let result = value.divided(atDistance: 0.3, from: edge)
        r.record("slice_\(index)", components(result.slice))
        r.record("remainder_\(index)", components(result.remainder))
    }
}
