// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_equality_same_cubic(_ r: Recorder) {
    func makePath() -> CGMutablePath {
        let p = CGMutablePath()
        p.move(to: CGPoint(x: 1, y: 2))
        p.addCurve(to: CGPoint(x: 4, y: 5), control1: CGPoint(x: 2, y: 2), control2: CGPoint(x: 3, y: 4))
        return p
    }
    let a = makePath()
    let b = makePath()
    let equal = a == b
    r.record("equal", equal)
    if equal {
        r.record("hashAgrees", a.hashValue == b.hashValue)
    }
}
