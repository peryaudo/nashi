// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_nonfinite_divide(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    func components(_ value: CGRect) -> [String] {
        bits([value.origin.x, value.origin.y, value.size.width, value.size.height])
    }
    let values: [CGRect] = [
        CGRect(x: -CGFloat.infinity, y: 3.25, width: 8, height: 6),
        CGRect(x: 2.25, y: -CGFloat.infinity, width: 8, height: 6),
        CGRect(x: CGFloat.nan, y: 3.25, width: 8, height: 6),
        CGRect(x: 2.25, y: CGFloat.nan, width: 8, height: 6),
        CGRect(x: 2.25, y: 3.25, width: CGFloat.infinity, height: 6),
        CGRect(x: 2.25, y: 3.25, width: -CGFloat.infinity, height: 6),
        CGRect(x: 2.25, y: 3.25, width: 8, height: CGFloat.infinity),
        CGRect(x: 2.25, y: 3.25, width: 8, height: -CGFloat.infinity)
    ]
    let distances: [CGFloat] = [1.25]
    let edges: [CGRectEdge] = [.minXEdge, .minYEdge, .maxXEdge, .maxYEdge]
    for (index, value) in values.enumerated() {
        for (edgeIndex, edge) in edges.enumerated() {
            for (distanceIndex, distance) in distances.enumerated() {
                let result = value.divided(atDistance: distance, from: edge)
                r.record("slice_\(index)_\(edgeIndex)_\(distanceIndex)", components(result.slice))
                r.record("remainder_\(index)_\(edgeIndex)_\(distanceIndex)", components(result.remainder))
            }
        }
    }
}
