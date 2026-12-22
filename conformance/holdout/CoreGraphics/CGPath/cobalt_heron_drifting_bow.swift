// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_cobalt_heron_drifting_bow(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: CGPoint(x: 46, y: 31))
    p.addQuadCurve(to: CGPoint(x: 38, y: 7), control: CGPoint(x: 62, y: 22))
    p.move(to: CGPoint(x: 80, y: 70))
    p.addRect(CGRect(x: 80, y: 70, width: 10, height: 10))
    let points: [CGPoint] = [CGPoint(x: 3, y: 7), CGPoint(x: 3, y: 18), CGPoint(x: 3, y: 31)]
    r.record("winding", points.map { p.contains($0) })
    r.record("evenOdd", points.map { p.contains($0, using: .evenOdd) })
}
