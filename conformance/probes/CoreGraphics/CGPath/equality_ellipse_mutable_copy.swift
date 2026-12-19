// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_equality_ellipse_mutable_copy(_ r: Recorder) {
    let a = CGPath(ellipseIn: CGRect(x: 10, y: 20, width: 30, height: 40), transform: nil)
    let answer = a.mutableCopy()
    r.record("exists", answer != nil)
    guard let b = answer else { return }
    let equal = a == b
    r.record("equal", equal)
    if equal {
        r.record("hashAgrees", a.hashValue == b.hashValue)
    }
}
