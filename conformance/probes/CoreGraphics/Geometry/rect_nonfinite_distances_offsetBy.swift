// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_nonfinite_distances_offsetBy(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    func components(_ value: CGRect) -> [String] {
        bits([value.origin.x, value.origin.y, value.size.width, value.size.height])
    }
    let horizontal: [CGRect] = [
        CGRect(x: -CGFloat.infinity, y: 0, width: 4, height: 1),
        CGRect(x: -CGFloat.infinity, y: 0, width: 7, height: 1),
        CGRect(x: CGFloat.nan, y: 0, width: 4, height: 1),
        CGRect(x: 2, y: 0, width: CGFloat.infinity, height: 1),
        CGRect(x: 5, y: 0, width: CGFloat.infinity, height: 1),
        CGRect(x: 2, y: 0, width: -CGFloat.infinity, height: 1),
        CGRect(x: 5, y: 0, width: -CGFloat.infinity, height: 1),
        CGRect(x: -CGFloat.infinity, y: 0, width: CGFloat.infinity, height: 1)
    ]
    let vertical = horizontal.map {
        CGRect(x: $0.origin.y, y: $0.origin.x, width: $0.size.height, height: $0.size.width)
    }
    let distances: [CGFloat] = [-.infinity, .infinity, .nan, 0, 1.25, -1.25]
    for (axis, values) in [horizontal, vertical].enumerated() {
        for (index, value) in values.enumerated() {
            r.record("results_\(axis)_\(index)", distances.map { distance in
                let dx: CGFloat = axis == 0 ? distance : 0
                let dy: CGFloat = axis == 1 ? distance : 0
                return components(value.offsetBy(dx: dx, dy: dy))
            })
        }
    }
}
