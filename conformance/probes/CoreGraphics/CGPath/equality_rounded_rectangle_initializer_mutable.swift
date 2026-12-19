// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_equality_rounded_rectangle_initializer_mutable(_ r: Recorder) {
    let rect = CGRect(x: 10, y: 20, width: 30, height: 40)
    let a = CGPath(roundedRect: rect, cornerWidth: 8, cornerHeight: 5, transform: nil)
    let b = CGMutablePath()
    b.addRoundedRect(in: rect, cornerWidth: 8, cornerHeight: 5)
    let equal = a == b
    r.record("equal", equal)
    if equal {
        r.record("hashAgrees", a.hashValue == b.hashValue)
    }
}
