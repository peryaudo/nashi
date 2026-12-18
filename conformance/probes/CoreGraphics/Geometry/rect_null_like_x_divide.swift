// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_null_like_x_divide(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    func components(_ value: CGRect) -> [String] {
        bits([value.origin.x, value.origin.y, value.size.width, value.size.height])
    }
    let value = CGRect(x: CGFloat.infinity, y: 1, width: 2, height: 3)
    let edges: [CGRectEdge] = [.minXEdge, .minYEdge, .maxXEdge, .maxYEdge]
    for (index, edge) in edges.enumerated() {
        let result = value.divided(atDistance: 1, from: edge)
        r.record("slice_\(index)", components(result.slice))
        r.record("remainder_\(index)", components(result.remainder))
    }
}
