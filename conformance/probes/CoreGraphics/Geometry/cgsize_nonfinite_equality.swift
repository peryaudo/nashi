// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgsize_nonfinite_equality(_ r: Recorder) {
    let pairs: [(CGSize, CGSize)] = [
        (CGSize(width: CGFloat.infinity, height: 3), CGSize(width: CGFloat.infinity, height: 3)),
        (CGSize(width: -CGFloat.infinity, height: 3), CGSize(width: -CGFloat.infinity, height: 3)),
        (CGSize(width: CGFloat.infinity, height: 3), CGSize(width: -CGFloat.infinity, height: 3)),
        (CGSize(width: 2, height: CGFloat.infinity), CGSize(width: 2, height: CGFloat.infinity)),
        (CGSize(width: 2, height: -CGFloat.infinity), CGSize(width: 2, height: -CGFloat.infinity)),
        (CGSize(width: 2, height: CGFloat.infinity), CGSize(width: 2, height: -CGFloat.infinity)),
        (CGSize(width: 2, height: CGFloat.nan), CGSize(width: 2, height: CGFloat.nan)),
        (CGSize(width: 2, height: CGFloat.nan), CGSize(width: 2, height: 3))
    ]
    for (index, pair) in pairs.enumerated() {
        let (lhs, rhs) = pair
        r.record("equal_\(index)", lhs == rhs)
        r.record("equalTo_\(index)", lhs.equalTo(rhs))
        r.record("reverseEqualTo_\(index)", rhs.equalTo(lhs))
    }
}
