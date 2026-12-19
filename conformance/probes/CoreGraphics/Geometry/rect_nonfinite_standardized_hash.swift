// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_nonfinite_standardized_hash(_ r: Recorder) {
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
        for (index, value) in values.enumerated() {
            var stored = Hasher()
            stored.combine(value.origin)
            stored.combine(value.size)
            let normalized = value.standardized
            var standardized = Hasher()
            standardized.combine(normalized.origin)
            standardized.combine(normalized.size)
            r.record("storedComponents_\(axis)_\(index)", stored.finalize() == value.hashValue)
            r.record("standardizedComponents_\(axis)_\(index)", standardized.finalize() == value.hashValue)
            r.record("standardizedValue_\(axis)_\(index)", normalized.hashValue == value.hashValue)
        }
        let lhs = values[5]
        let rhs = values[6]
        r.record("negativeExtentPair_\(axis)", lhs.hashValue == rhs.hashValue)
    }
}
