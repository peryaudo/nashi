// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_point_contains_reversed_rounding(_ r: Recorder) {
    let value = CGRect(x: 0.1, y: 0.1, width: -0.7, height: -0.7)
    let farEdge = CGFloat(0.1) + CGFloat(-0.7) + CGFloat(0.7)
    let points = [CGPoint(x: farEdge.nextDown, y: 0), CGPoint(x: farEdge, y: 0), CGPoint(x: 0.1, y: 0)]
    r.record("contained", points.map { value.contains($0) })
}
