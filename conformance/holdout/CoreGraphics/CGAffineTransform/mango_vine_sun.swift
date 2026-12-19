// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_mango_vine_sun(_ r: Recorder) {
    let v = CGPoint(x: -5, y: 8).applying(CGAffineTransform(a: 2, b: 3, c: -4, d: 5, tx: 7, ty: -11))
    r.record("point", [Double(v.x), Double(v.y)])
}
