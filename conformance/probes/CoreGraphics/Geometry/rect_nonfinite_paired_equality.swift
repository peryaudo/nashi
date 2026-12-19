// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_nonfinite_paired_equality(_ r: Recorder) {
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
    for (axis, values) in [horizontal, vertical].enumerated() {
        for (index, lhs) in values.enumerated() {
            r.record("equal_\(axis)_\(index)", values.map { lhs == $0 })
            r.record("equalTo_\(axis)_\(index)", values.map { lhs.equalTo($0) })
        }
    }
}
