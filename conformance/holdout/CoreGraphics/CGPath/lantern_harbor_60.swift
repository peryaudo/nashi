// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_lantern_harbor_60(_ r: Recorder) {
    let a = CGMutablePath()
    a.move(to: CGPoint(x: 15, y: 7))
    let b = CGMutablePath()
    b.move(to: CGPoint(x: 15, y: 7))
    r.record("equal", a == b)
    r.record("hashAgrees", a == b ? a.hashValue == b.hashValue : true)
}
