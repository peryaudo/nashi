// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_equality_set_mutation(_ r: Recorder) {
    let a = CGMutablePath()
    a.addRect(CGRect(x: 1, y: 2, width: 3, height: 4))
    let b = a.copy()!
    let set: Set<CGPath> = [a, b]
    r.record("equalBefore", a == b)
    r.record("setCount", set.count)
    a.move(to: CGPoint(x: 10, y: 20))
    r.record("equalAfter", a == b)
}
