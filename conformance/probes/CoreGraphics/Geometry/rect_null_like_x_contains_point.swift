// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_null_like_x_contains_point(_ r: Recorder) {
    let value = CGRect(x: CGFloat.infinity, y: 1, width: 2, height: 3)
    let points = [CGPoint.zero, CGPoint(x: 1, y: 2), CGPoint(x: CGFloat.infinity, y: 2), CGPoint(x: 2, y: CGFloat.infinity)]
    r.record("answers", points.map { value.contains($0) })
}
