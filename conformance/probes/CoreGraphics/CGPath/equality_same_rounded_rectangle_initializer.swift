// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_equality_same_rounded_rectangle_initializer(_ r: Recorder) {
    let rect = CGRect(x: 10, y: 20, width: 30, height: 40)
    let a = CGPath(roundedRect: rect, cornerWidth: 8, cornerHeight: 5, transform: nil)
    let b = CGPath(roundedRect: rect, cornerWidth: 8, cornerHeight: 5, transform: nil)
    let equal = a == b
    r.record("equal", equal)
    if equal {
        r.record("hashAgrees", a.hashValue == b.hashValue)
    }
}
