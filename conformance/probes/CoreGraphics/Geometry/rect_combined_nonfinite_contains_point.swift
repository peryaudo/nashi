// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_combined_nonfinite_contains_point(_ r: Recorder) {
    let values: [CGRect] = [
        CGRect(x: -CGFloat.infinity, y: 0, width: CGFloat.infinity, height: 1),
        CGRect(x: 0, y: -CGFloat.infinity, width: 1, height: CGFloat.infinity)
    ]
    let points: [CGPoint] = [
        .zero, CGPoint(x: 0.5, y: 0.5), CGPoint(x: -1, y: -1),
        CGPoint(x: -CGFloat.infinity, y: 0.5), CGPoint(x: 0.5, y: -CGFloat.infinity),
        CGPoint(x: CGFloat.infinity, y: 0.5), CGPoint(x: 0.5, y: CGFloat.infinity),
        CGPoint(x: CGFloat.nan, y: 0.5), CGPoint(x: 0.5, y: CGFloat.nan)
    ]
    for (index, value) in values.enumerated() {
        r.record("answers_\(index)", points.map { value.contains($0) })
    }
}
