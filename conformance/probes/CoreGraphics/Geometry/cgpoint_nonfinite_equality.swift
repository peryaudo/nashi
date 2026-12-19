// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgpoint_nonfinite_equality(_ r: Recorder) {
    let pairs: [(CGPoint, CGPoint)] = [
        (CGPoint(x: CGFloat.infinity, y: 3), CGPoint(x: CGFloat.infinity, y: 3)),
        (CGPoint(x: -CGFloat.infinity, y: 3), CGPoint(x: -CGFloat.infinity, y: 3)),
        (CGPoint(x: CGFloat.infinity, y: 3), CGPoint(x: -CGFloat.infinity, y: 3)),
        (CGPoint(x: 2, y: CGFloat.infinity), CGPoint(x: 2, y: CGFloat.infinity)),
        (CGPoint(x: 2, y: -CGFloat.infinity), CGPoint(x: 2, y: -CGFloat.infinity)),
        (CGPoint(x: 2, y: CGFloat.infinity), CGPoint(x: 2, y: -CGFloat.infinity)),
        (CGPoint(x: 2, y: CGFloat.nan), CGPoint(x: 2, y: CGFloat.nan)),
        (CGPoint(x: 2, y: CGFloat.nan), CGPoint(x: 2, y: 3))
    ]
    for (index, pair) in pairs.enumerated() {
        let (lhs, rhs) = pair
        r.record("equal_\(index)", lhs == rhs)
        r.record("equalTo_\(index)", lhs.equalTo(rhs))
        r.record("reverseEqualTo_\(index)", rhs.equalTo(lhs))
    }
}
