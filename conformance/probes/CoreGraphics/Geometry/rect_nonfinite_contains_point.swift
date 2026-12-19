// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_nonfinite_contains_point(_ r: Recorder) {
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
    let points: [CGPoint] = [
        CGPoint(x: 3, y: 4), CGPoint(x: -3, y: -4),
        CGPoint(x: -CGFloat.infinity, y: 4), CGPoint(x: 3, y: -CGFloat.infinity),
        CGPoint(x: CGFloat.infinity, y: 4), CGPoint(x: 3, y: CGFloat.infinity),
        CGPoint(x: CGFloat.nan, y: 4), CGPoint(x: 3, y: CGFloat.nan)
    ]
    for (index, value) in values.enumerated() {
        r.record("answers_\(index)", points.map { value.contains($0) })
    }
}
