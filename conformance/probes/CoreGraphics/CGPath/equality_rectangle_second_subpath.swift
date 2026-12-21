// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_equality_rectangle_second_subpath(_ r: Recorder) {
    let a = CGMutablePath()
    a.addRect(CGRect(x: 0, y: 0, width: 10, height: 10))
    let b = CGMutablePath()
    b.move(to: CGPoint(x: 0, y: 0))
    b.addLine(to: CGPoint(x: 10, y: 0))
    b.addLine(to: CGPoint(x: 10, y: 10))
    b.addLine(to: CGPoint(x: 0, y: 10))
    b.closeSubpath()
    for path in [a, b] {
        path.move(to: CGPoint(x: 20, y: 20))
        path.addLine(to: CGPoint(x: 30, y: 25))
    }
    r.record("equal", a == b)
    r.record("hashAgrees", a.hashValue == b.hashValue)
}
