// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_equality_straight_curve(_ r: Recorder) {
    let a = CGMutablePath()
    a.addLines(between: [CGPoint(x: 0, y: 0), CGPoint(x: 10, y: 0), CGPoint(x: 10, y: 10), CGPoint(x: 0, y: 10)])
    a.closeSubpath()
    let b = CGMutablePath()
    b.move(to: .zero)
    b.addQuadCurve(to: CGPoint(x: 10, y: 0), control: CGPoint(x: 5, y: 0))
    b.addLine(to: CGPoint(x: 10, y: 10))
    b.addLine(to: CGPoint(x: 0, y: 10))
    b.closeSubpath()
    r.record("equal", a == b)
    r.record("hashAgrees", a == b ? a.hashValue == b.hashValue : true)
}
