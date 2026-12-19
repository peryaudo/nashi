// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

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

func probe_CoreGraphics_PathDerived_meeting_crossing_lines(_ r: Recorder) {
    let a = poly([pt(-50, 50), pt(150, 50)])
    let b = poly([pt(50, 0), pt(50, 100)])
    r.record("forward", a.intersects(b))
    r.record("reverse", b.intersects(a))
}
