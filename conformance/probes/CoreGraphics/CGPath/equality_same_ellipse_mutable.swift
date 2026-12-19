// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_equality_same_ellipse_mutable(_ r: Recorder) {
    let rect = CGRect(x: 10, y: 20, width: 30, height: 40)
    func makePath() -> CGMutablePath {
        let p = CGMutablePath()
        p.addEllipse(in: rect)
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
