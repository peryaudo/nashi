// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_containment_quadratic_boundary(_ r: Recorder) {
    let path = CGMutablePath()
    path.move(to: CGPoint(x: 0, y: 0))
    path.addQuadCurve(to: CGPoint(x: 100, y: 0), control: CGPoint(x: 50, y: 100))
    let points = [CGPoint(x: 25, y: 37.5), CGPoint(x: 50, y: 50)]
    r.record("winding", points.map { path.contains($0, using: .winding) })
    r.record("evenOdd", points.map { path.contains($0, using: .evenOdd) })
}
