// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_point_contains_1(_ r: Recorder) {
    let value: CGRect = CGRect(x: 10, y: 9, width: -8, height: -6)
    let points = [CGPoint(x: 2, y: 3), CGPoint(x: 10, y: 3), CGPoint(x: 2, y: 9), CGPoint(x: 10, y: 9), CGPoint(x: 2, y: 5), CGPoint(x: 10, y: 5), CGPoint(x: 5, y: 3), CGPoint(x: 5, y: 9), CGPoint(x: 5, y: 5), CGPoint(x: 0, y: 0), CGPoint(x: CGFloat.nan, y: 5)]
    r.record("contained", points.map { value.contains($0) })
}
