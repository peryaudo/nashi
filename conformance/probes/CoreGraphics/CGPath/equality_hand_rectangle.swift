// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_equality_hand_rectangle(_ r: Recorder) {
    let a = CGPath(rect: CGRect(x: 0, y: 0, width: 10, height: 10), transform: nil)
    let b = CGMutablePath()
    b.addLines(between: [CGPoint(x: 0, y: 0), CGPoint(x: 10, y: 0), CGPoint(x: 10, y: 10), CGPoint(x: 0, y: 10)])
    b.closeSubpath()
    r.record("equal", a == b)
    r.record("hashAgrees", a == b ? a.hashValue == b.hashValue : true)
}
