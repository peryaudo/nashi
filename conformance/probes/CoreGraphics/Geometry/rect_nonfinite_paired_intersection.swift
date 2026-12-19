// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_nonfinite_paired_intersection(_ r: Recorder) {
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
    for (axis, values) in [horizontal, vertical].enumerated() {
        for (index, lhs) in values.enumerated() {
            r.record("results_\(axis)_\(index)", values.map { components(lhs.intersection($0)) })
        }
        let finite = CGRect(x: 0, y: 0, width: 3, height: 3)
        let combined = values[7]
        let other: [CGRect] = [finite, .null, .infinite]
        r.record("combinedLeft_\(axis)", other.map { components(combined.intersection($0)) })
        r.record("combinedRight_\(axis)", other.map { components($0.intersection(combined)) })
    }
}
