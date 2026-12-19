// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_equality_same_line(_ r: Recorder) {
    func makePath() -> CGMutablePath {
        let p = CGMutablePath()
        p.move(to: .zero)
        p.addLine(to: CGPoint(x: 10, y: 0))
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
