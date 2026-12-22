// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_containment_earlier_quadratic_levels(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: CGPoint(x: 10, y: 0))
    p.addQuadCurve(to: CGPoint(x: 20, y: 20), control: CGPoint(x: 30, y: 5))
    p.move(to: CGPoint(x: 50, y: 50))
    p.addRect(CGRect(x: 50, y: 50, width: 10, height: 10))
    let points: [CGPoint] = [CGPoint(x: 0, y: 0), CGPoint(x: 0, y: 10), CGPoint(x: 0, y: 20)]
    r.record("winding", points.map { p.contains($0) })
    r.record("evenOdd", points.map { p.contains($0, using: .evenOdd) })
}
