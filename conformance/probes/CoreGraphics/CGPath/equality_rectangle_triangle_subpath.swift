// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_equality_rectangle_triangle_subpath(_ r: Recorder) {
    let generated = CGMutablePath()
    generated.addRect(CGRect(x: 10, y: 20, width: 30, height: 40))
    let hand = CGMutablePath()
    hand.move(to: CGPoint(x: 10, y: 20))
    hand.addLine(to: CGPoint(x: 40, y: 20))
    hand.addLine(to: CGPoint(x: 40, y: 60))
    hand.addLine(to: CGPoint(x: 10, y: 60))
    hand.closeSubpath()

    r.record("beforeEqual", generated == hand)
    for path in [generated, hand] {
        path.move(to: CGPoint(x: 60, y: 70))
        path.addLine(to: CGPoint(x: 80, y: 70))
        path.addLine(to: CGPoint(x: 70, y: 85))
    }
    r.record("openEqual", generated == hand)
    r.record("openHashAgrees", generated == hand ? generated.hashValue == hand.hashValue : true)

    generated.closeSubpath()
    hand.closeSubpath()
    r.record("closedEqual", generated == hand)
    r.record("closedHashAgrees", generated == hand ? generated.hashValue == hand.hashValue : true)
}
