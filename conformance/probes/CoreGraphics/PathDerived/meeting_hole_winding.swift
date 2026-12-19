// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func rect(_ x: CGFloat = 0, _ y: CGFloat = 0, _ w: CGFloat = 100, _ h: CGFloat = 100) -> CGPath {
    CGPath(rect: CGRect(x: x, y: y, width: w, height: h), transform: nil)
}

private func poly(_ points: [CGPoint], closed: Bool = false) -> CGMutablePath {
    let p = CGMutablePath()
    if let first = points.first {
        p.move(to: first)
        for point in points.dropFirst() { p.addLine(to: point) }
        if closed { p.closeSubpath() }
    }
    return p
}

private func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

private func nested(_ opposite: Bool = false) -> CGMutablePath {
    let p = CGMutablePath()
    p.addPath(rect())
    if opposite {
        p.addPath(poly([pt(25, 25), pt(25, 75), pt(75, 75), pt(75, 25)], closed: true))
    } else {
        p.addPath(rect(25, 25, 50, 50))
    }
    return p
}

func probe_CoreGraphics_PathDerived_meeting_hole_winding(_ r: Recorder) {
    let a = nested()
    let b = rect(40, 40, 20, 20)
    r.record("forward", a.intersects(b, using: .winding))
    r.record("reverse", b.intersects(a, using: .winding))
}
