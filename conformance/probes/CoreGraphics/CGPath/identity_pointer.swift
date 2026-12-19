// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_identity_pointer(_ r: Recorder) {
    let box = CGRect(x: 10, y: 20, width: 30, height: 40)
    var t = CGAffineTransform.identity
    let a = CGPath(rect: box, transform: nil)
    let b = CGPath(rect: box, transform: &t)
    let c = CGMutablePath()
    c.addRect(box)
    r.record("equal", [a == b, a == c, b == c])
}
