// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_equality_special(_ r: Recorder) {
    let pairs: [(CGRect, CGRect)] = [(.null, CGRect(x: CGFloat.infinity, y: 2, width: 3, height: 4)), (.infinite, .infinite), (.zero, CGRect(x: -0.0, y: -0.0, width: -0.0, height: -0.0))]
    for (index, pair) in pairs.enumerated() {
        let (lhs, rhs) = pair
        r.record("equal_\(index)", lhs == rhs)
        r.record("equalTo_\(index)", lhs.equalTo(rhs))
        r.record("matchingHashes_\(index)", lhs == rhs ? lhs.hashValue == rhs.hashValue : false)
    }
}
