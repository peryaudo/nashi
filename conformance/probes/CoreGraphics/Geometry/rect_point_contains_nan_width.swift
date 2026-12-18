// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_point_contains_nan_width(_ r: Recorder) {
    let value = CGRect(x: 2, y: 3, width: CGFloat.nan, height: 6)
    let points: [CGPoint] = [
        CGPoint(x: 5, y: 5),
        CGPoint(x: 2, y: 5),
        CGPoint(x: 1, y: 5),
        CGPoint(x: 1000000, y: 5),
        CGPoint(x: 5, y: 2),
        CGPoint(x: 5, y: 9),
        CGPoint(x: 5, y: 10),
    ]
    r.record("contained", points.map { value.contains($0) })
}
