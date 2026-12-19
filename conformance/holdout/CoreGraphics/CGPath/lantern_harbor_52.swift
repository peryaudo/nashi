// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_lantern_harbor_52(_ r: Recorder) {
    let a = CGMutablePath()
    a.move(to: CGPoint(x: 8, y: 4))
    let b = CGMutablePath()
    b.move(to: CGPoint(x: 8, y: 4))
    r.record("equal", a == b)
    r.record("hashAgrees", a == b ? a.hashValue == b.hashValue : true)
}
