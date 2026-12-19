// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgpoint_nonfinite_hash(_ r: Recorder) {
    let values: [CGPoint] = [
        CGPoint(x: CGFloat.infinity, y: 3),
        CGPoint(x: -CGFloat.infinity, y: 3),
        CGPoint(x: 2, y: CGFloat.infinity),
        CGPoint(x: 2, y: -CGFloat.infinity),
        CGPoint(x: 2, y: CGFloat.nan)
    ]
    for (index, value) in values.enumerated() {
        var hasher = Hasher()
        hasher.combine(value.x)
        hasher.combine(value.y)
        r.record("componentHash_\(index)", hasher.finalize() == value.hashValue)
    }
}
