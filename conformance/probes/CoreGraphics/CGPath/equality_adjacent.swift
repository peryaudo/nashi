// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_equality_adjacent(_ r: Recorder) {
    let a = CGMutablePath()
    a.move(to: CGPoint(x: 1, y: 2))
    let b = CGMutablePath()
    b.move(to: CGPoint(x: CGFloat(1).nextUp, y: 2))
    r.record("equal", a == b)
    r.record("hashAgrees", a == b ? a.hashValue == b.hashValue : true)
}
