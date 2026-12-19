// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_nonfinite_intersection(_ r: Recorder) {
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
    let others: [CGRect] = [
        CGRect(x: 3, y: 4, width: 2, height: 3),
        CGRect(x: -5, y: -4, width: 2, height: 3),
        .null, .infinite
    ]
    for (index, value) in values.enumerated() {
        for (otherIndex, other) in others.enumerated() {
            r.record("left_\(index)_\(otherIndex)", components(value.intersection(other)))
            r.record("right_\(index)_\(otherIndex)", components(other.intersection(value)))
        }
    }
}
