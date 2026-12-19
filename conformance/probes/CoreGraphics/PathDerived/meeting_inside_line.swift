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

func probe_CoreGraphics_PathDerived_meeting_inside_line(_ r: Recorder) {
    let a = poly([pt(20, 50), pt(80, 50)])
    let b = rect()
    r.record("forward", a.intersects(b))
    r.record("reverse", b.intersects(a))
}
