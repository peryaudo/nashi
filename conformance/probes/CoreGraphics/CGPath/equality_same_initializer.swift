// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_equality_same_initializer(_ r: Recorder) {
    let a = CGPath(rect: CGRect(x: 0, y: 0, width: 10, height: 10), transform: nil)
    let b = CGPath(rect: CGRect(x: 0, y: 0, width: 10, height: 10), transform: nil)
    r.record("equal", a == b)
    r.record("hashAgrees", a == b ? a.hashValue == b.hashValue : true)
}
