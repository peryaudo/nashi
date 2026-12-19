// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_equality_hand_rectangle_mutable_copy(_ r: Recorder) {
    func makePath() -> CGMutablePath {
        let p = CGMutablePath()
        p.addLines(between: [CGPoint(x: 0, y: 0), CGPoint(x: 10, y: 0), CGPoint(x: 10, y: 10), CGPoint(x: 0, y: 10)])
        p.closeSubpath()
        return p
    }
    let a = makePath()
    let answer = a.mutableCopy()
    r.record("exists", answer != nil)
    guard let b = answer else { return }
    let equal = a == b
    r.record("equal", equal)
    if equal {
        r.record("hashAgrees", a.hashValue == b.hashValue)
    }
}
